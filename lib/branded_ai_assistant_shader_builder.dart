import 'package:material_ui/material_ui.dart';
import 'dart:ui';
import 'shader_builder.dart';
import 'shader_params.dart';

class BrandedAiAssistantShaderBuilder extends CustomShaderBuilder {
  const BrandedAiAssistantShaderBuilder();

  @override
  bool get requiresImageSampler => false;

  @override
  Duration? get animationDuration => null; // Unbounded animation

  @override
  void setUniforms(
    FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  }) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time);
  }

  @override
  Widget buildShader(
    ShaderMetadata metadata,
    FragmentShader shader,
    Size size,
    double time,
    Widget? child, {
    ShaderParamValues paramValues = const {},
  }) {
    return ClipRect(
      child: MouseRegion(
        onHover: (event) {
          // Update shader uniforms based on hover position
          final hoverPosition = event.localPosition;
          shader.setFloat(3, hoverPosition.dx);
          shader.setFloat(4, hoverPosition.dy);
        },
        child: CustomPaint(
          size: Size.infinite,
          painter: _BrandedAiAssistantShaderPainter(shader),
        ),
      ),
    );
  }

  @override
  Widget? childBuilder(BuildContext context) {
    return null;
  }
}

class _BrandedAiAssistantShaderPainter extends CustomPainter {
  final FragmentShader shader;

  _BrandedAiAssistantShaderPainter(this.shader);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
