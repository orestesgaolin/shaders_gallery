import 'package:material_ui/material_ui.dart';
import 'dart:ui';
import 'shader_builder.dart';
import 'shader_params.dart';

class RingsShaderBuilder extends CustomShaderBuilder {
  const RingsShaderBuilder();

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
    return _InteractiveRingsWidget(shader: shader, size: size);
  }

  @override
  Widget? childBuilder(BuildContext context) {
    return null;
  }
}

class _InteractiveRingsWidget extends StatefulWidget {
  final FragmentShader shader;
  final Size size;

  const _InteractiveRingsWidget({required this.shader, required this.size});

  @override
  State<_InteractiveRingsWidget> createState() => _InteractiveRingsWidgetState();
}

class _InteractiveRingsWidgetState extends State<_InteractiveRingsWidget> {
  late double _mouseX;
  late double _mouseY;
  double _interactionStrength = 0.5;

  @override
  void initState() {
    super.initState();
    _mouseX = widget.size.width * 0.5;
    _mouseY = widget.size.height * 0.5;
    _applyInteractionUniforms();
  }

  @override
  void didUpdateWidget(covariant _InteractiveRingsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shader != widget.shader) {
      _applyInteractionUniforms();
    }
  }

  void _applyInteractionUniforms() {
    widget.shader
      ..setFloat(3, _interactionStrength)
      ..setFloat(4, _mouseX)
      ..setFloat(5, _mouseY);
  }

  void _updateInteraction(double x, double y, double strength) {
    setState(() {
      _mouseX = x;
      _mouseY = y;
      _interactionStrength = strength;
    });
    _applyInteractionUniforms();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        _updateInteraction(details.localPosition.dx, details.localPosition.dy, 1.0);
      },
      onTapUp: (_) {
        _updateInteraction(_mouseX, _mouseY, 0.5);
      },
      onTapCancel: () {
        _updateInteraction(_mouseX, _mouseY, 0.5);
      },
      onPanUpdate: (details) {
        _updateInteraction(details.localPosition.dx, details.localPosition.dy, 0.8);
      },
      onPanEnd: (_) {
        _updateInteraction(_mouseX, _mouseY, 0.5);
      },
      child: CustomPaint(
        size: Size.infinite,
        painter: _RingsShaderPainter(widget.shader),
      ),
    );
  }
}

class _RingsShaderPainter extends CustomPainter {
  final FragmentShader shader;

  _RingsShaderPainter(this.shader);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..shader = shader;
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
