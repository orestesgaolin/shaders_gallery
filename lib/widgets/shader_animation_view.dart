import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../shader_params.dart';

/// A widget that handles the animation and rendering of a shader.
///
/// Hoists [ShaderBuilder] and [CustomShaderBuilder.childBuilder] outside the
/// per-frame [AnimatedBuilder] to avoid per-frame widget allocations.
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

  double _accumulatedTime = 0.0;
  double _lastRawSeconds = 0.0;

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
    } else if (oldWidget.playing != widget.playing) {
      if (widget.playing) {
        _startPlayback();
      } else {
        _controller.stop();
      }
    }
  }

  void _configureController({required bool resetTime}) {
    final duration = widget.shaderInfo.builder.animationDuration;
    _controller.duration = duration ?? const Duration(seconds: 3600);
    _controller.reset();
    _lastRawSeconds = 0.0;
    if (resetTime) {
      _accumulatedTime = 0.0;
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
      widget.timeNotifier?.value = _accumulatedTime;
    } else {
      widget.timeNotifier?.value = _boundedAnimation.value;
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
              return AnimatedBuilder(
                animation: _controller,
                child: cachedChild,
                builder: (context, child) {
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
