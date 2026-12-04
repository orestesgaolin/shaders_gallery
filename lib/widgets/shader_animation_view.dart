import 'package:material_ui/material_ui.dart';
import 'package:flutter_shaders/flutter_shaders.dart';
import '../main.dart';

/// A widget that handles the animation and rendering of a shader.
///
/// This widget manages the animation controller and coordinates with the shader builder
/// to render the shader effect with proper timing and animation handling.
class ShaderAnimationView extends StatefulWidget {
  final ShaderInfo shaderInfo;

  const ShaderAnimationView({
    super.key,
    required this.shaderInfo,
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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _boundedAnimation = _boundedAnimatable.animate(_controller);
    _configureController();
  }

  @override
  void didUpdateWidget(covariant ShaderAnimationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shaderInfo.assetKey != widget.shaderInfo.assetKey ||
        oldWidget.shaderInfo.builder.animationDuration != widget.shaderInfo.builder.animationDuration) {
      _configureController();
    }
  }

  void _configureController() {
    final duration = widget.shaderInfo.builder.animationDuration;
    _controller.reset();

    if (duration != null) {
      // Bounded animation
      _controller.duration = duration;
      _controller.repeat(reverse: true);
    } else {
      // Unbounded animation - use a long duration and repeat without reverse
      _controller.duration = const Duration(seconds: 3600); // 1 hour cycle for continuous time
      _controller.repeat();
    }
  }

  @override
  void dispose() {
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
                  final duration = widget.shaderInfo.builder.animationDuration;
                  final double timeValue = duration != null
                      ? _boundedAnimation.value
                      : _controller.value * _controller.duration!.inSeconds;

                  widget.shaderInfo.builder.setUniforms(shader, size.biggest, timeValue);

                  return widget.shaderInfo.builder.buildShader(
                    widget.shaderInfo.metadata,
                    shader,
                    size.biggest,
                    timeValue,
                    child,
                  );
                },
              );
            },
          );
        },
      ),
    );

    if (widget.shaderInfo.aspectRatio != null) {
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
