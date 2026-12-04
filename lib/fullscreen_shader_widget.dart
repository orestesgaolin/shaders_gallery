import 'package:material_ui/material_ui.dart';
import 'package:flutter_shaders/flutter_shaders.dart';
import 'main.dart';

/// A widget that displays a shader in full screen for screenshot purposes
class FullscreenShaderWidget extends StatefulWidget {
  final ShaderInfo shaderInfo;

  const FullscreenShaderWidget({
    super.key,
    required this.shaderInfo,
  });

  @override
  State<FullscreenShaderWidget> createState() => _FullscreenShaderWidgetState();
}

class _FullscreenShaderWidgetState extends State<FullscreenShaderWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _configureController();
  }

  @override
  void didUpdateWidget(covariant FullscreenShaderWidget oldWidget) {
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
    } else {
      // Unbounded animation - use a long duration
      _controller.duration = const Duration(seconds: 3600);
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shaderChild = widget.shaderInfo.builder.childBuilder(context);

    return ShaderBuilder(
      assetKey: widget.shaderInfo.assetKey,
      child: shaderChild,
      (context, shader, cachedChild) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return AnimatedBuilder(
              animation: _controller,
              child: cachedChild,
              builder: (context, child) {
                final duration = widget.shaderInfo.builder.animationDuration;
                final double timeValue = duration != null
                    ? _controller.value
                    : _controller.value * _controller.duration!.inSeconds;

                widget.shaderInfo.builder.setUniforms(shader, constraints.biggest, timeValue);

                return SizedBox.expand(
                  child: widget.shaderInfo.builder.buildShader(
                    widget.shaderInfo.metadata,
                    shader,
                    constraints.biggest,
                    timeValue,
                    child,
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
