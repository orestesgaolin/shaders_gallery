import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../shader_params.dart';

/// A widget that handles the animation and rendering of a shader.
///
/// Hoists [ShaderBuilder] and [CustomShaderBuilder.childBuilder] outside the
/// per-frame [AnimatedBuilder], and uses [CustomShaderBuilder.effectiveTime]
/// to skip redundant uniform writes and repaints on idle frames for
/// non-continuous shaders (such as Image Dithering).
class ShaderAnimationView extends StatefulWidget {
  final ShaderInfo shaderInfo;
  final ShaderParamValues paramValues;
  final bool playing;
  final double speed;
  final ValueNotifier<double>? timeNotifier;
  final bool ignoreDefaultAspectRatio;

  const ShaderAnimationView({
    super.key,
    required this.shaderInfo,
    this.paramValues = const {},
    this.playing = true,
    this.speed = 1.0,
    this.timeNotifier,
    this.ignoreDefaultAspectRatio = false,
  });

  @override
  State<ShaderAnimationView> createState() => _ShaderAnimationViewState();
}

class _ShaderAnimationViewState extends State<ShaderAnimationView> with SingleTickerProviderStateMixin {
  static final Animatable<double> _boundedAnimatable = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 50.0,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 50.0,
    ),
  ]);

  late final AnimationController _controller;
  late final Animation<double> _boundedAnimation;
  final ValueNotifier<int> _renderTick = ValueNotifier<int>(0);

  double _accumulatedTime = 0.0;
  double _lastRawSeconds = 0.0;
  double _lastEffectiveTime = double.nan;
  int _lastDisplayedDeciSecond = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _boundedAnimation = _boundedAnimatable.animate(_controller);
    _controller.addListener(_onTick);
    _configureController(resetTime: true);
  }

  @override
  void didUpdateWidget(covariant ShaderAnimationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shaderChanged = oldWidget.shaderInfo.assetKey != widget.shaderInfo.assetKey ||
        oldWidget.shaderInfo.builder.animationDuration != widget.shaderInfo.builder.animationDuration;

    if (shaderChanged) {
      _configureController(resetTime: true);
    } else {
      if (oldWidget.paramValues != widget.paramValues) {
        _lastEffectiveTime = double.nan;
      }
      if (oldWidget.playing != widget.playing) {
        if (widget.playing) {
          _startPlayback();
        } else {
          _controller.stop();
        }
      }
    }
  }

  void _configureController({required bool resetTime}) {
    final duration = widget.shaderInfo.builder.animationDuration;
    _controller.duration = duration ?? const Duration(seconds: 3600);
    _controller.reset();
    _lastRawSeconds = 0.0;
    _lastEffectiveTime = double.nan;
    if (resetTime) {
      _accumulatedTime = 0.0;
      _lastDisplayedDeciSecond = 0;
      widget.timeNotifier?.value = 0.0;
    }

    if (widget.playing) {
      _startPlayback();
    }
  }

  void _startPlayback() {
    final duration = widget.shaderInfo.builder.animationDuration;
    if (duration != null) {
      _controller.repeat(reverse: true);
    } else {
      _controller.repeat();
    }
  }

  void _onTick() {
    final duration = widget.shaderInfo.builder.animationDuration;
    final double currentTime;
    if (duration == null) {
      final ctrlDuration = _controller.duration;
      if (ctrlDuration == null) return;
      final rawSeconds = _controller.value * ctrlDuration.inSeconds;
      var delta = rawSeconds - _lastRawSeconds;
      if (delta < 0) {
        delta += ctrlDuration.inSeconds;
      }
      _lastRawSeconds = rawSeconds;
      _accumulatedTime += delta * widget.speed;
      currentTime = _accumulatedTime;
    } else {
      currentTime = _boundedAnimation.value;
    }

    // Throttle timeNotifier updates to 10Hz (0.1s steps) to avoid 60fps text
    // repaints in the floating transport bar while keeping telemetry smooth.
    final notifier = widget.timeNotifier;
    if (notifier != null) {
      final deci = (currentTime * 10).floor();
      if (deci != _lastDisplayedDeciSecond) {
        _lastDisplayedDeciSecond = deci;
        notifier.value = currentTime;
      }
    }

    // Only trigger a shader rebuild/uniform upload when the shader's effective
    // visual time actually changes.
    final eff = widget.shaderInfo.builder.effectiveTime(currentTime, widget.paramValues);
    if (eff != _lastEffectiveTime) {
      _lastEffectiveTime = eff;
      _renderTick.value = _renderTick.value + 1;
    }
  }

  double _currentTimeValue() {
    final duration = widget.shaderInfo.builder.animationDuration;
    if (duration != null) {
      return _boundedAnimation.value;
    }
    return _accumulatedTime;
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.dispose();
    _renderTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shaderChild = widget.shaderInfo.builder.childBuilder(context);

    Widget child = Padding(
      padding: widget.shaderInfo.padding ?? EdgeInsets.zero,
      child: ShaderBuilder(
        assetKey: widget.shaderInfo.assetKey,
        child: shaderChild,
        (context, shader, cachedChild) {
          return LayoutBuilder(
            builder: (context, size) {
              return ValueListenableBuilder<int>(
                valueListenable: _renderTick,
                child: cachedChild,
                builder: (context, _, child) {
                  final timeValue = _currentTimeValue();

                  widget.shaderInfo.builder.setUniforms(
                    shader,
                    size.biggest,
                    timeValue,
                    paramValues: widget.paramValues,
                  );

                  return widget.shaderInfo.builder.buildShader(
                    widget.shaderInfo.metadata,
                    shader,
                    size.biggest,
                    timeValue,
                    child,
                    paramValues: widget.paramValues,
                  );
                },
              );
            },
          );
        },
      ),
    );

    if (!widget.ignoreDefaultAspectRatio && widget.shaderInfo.aspectRatio != null) {
      child = AspectRatio(
        aspectRatio: widget.shaderInfo.aspectRatio!,
        child: child,
      );
    }

    if (widget.shaderInfo.backgroundColor != null) {
      child = ColoredBox(
        color: widget.shaderInfo.backgroundColor!,
        child: Center(child: child),
      );
    }

    return child;
  }
}
