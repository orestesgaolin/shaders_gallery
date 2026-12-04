import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:material_ui/material_ui.dart';

import 'paper_noise_texture.dart';
import 'shader_builder.dart';
import 'shader_params.dart';

class HalftoneCmykShaderBuilder extends CustomShaderBuilder {
  const HalftoneCmykShaderBuilder();

  @override
  Duration? get animationDuration => null;

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'size',
      uniformName: 'u_size',
      uniformIndex: 2,
      label: 'Dot Pitch',
      min: 0.05,
      max: 0.6,
      step: 0.02,
      defaultValue: 0.2,
    ),
    FloatParam(
      key: 'contrast',
      uniformName: 'u_contrast',
      uniformIndex: 3,
      label: 'Contrast',
      min: 0.4,
      max: 2.0,
      step: 0.05,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'softness',
      uniformName: 'u_softness',
      uniformIndex: 4,
      label: 'Ink Softness',
      min: 0.1,
      max: 1.5,
      step: 0.05,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'gridNoise',
      uniformName: 'u_gridNoise',
      uniformIndex: 5,
      label: 'Grid Jitter',
      min: 0.0,
      max: 0.8,
      step: 0.05,
      defaultValue: 0.2,
    ),
    FloatParam(
      key: 'grainOverlay',
      uniformName: 'u_grainOverlay',
      uniformIndex: 6,
      label: 'Paper Grain',
      min: 0.0,
      max: 0.8,
      step: 0.05,
      defaultValue: 0.0,
    ),
    ColorParam(
      key: 'colorBack',
      uniformName: 'u_colorBack',
      uniformIndex: 7,
      label: 'Paper Stock',
      defaultValue: Color(0xFFFBFAF5),
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Default Ink',
      values: {
        'size': 0.2,
        'contrast': 1.0,
        'softness': 1.0,
        'gridNoise': 0.2,
        'grainOverlay': 0.0,
        'colorBack': Color(0xFFFBFAF5),
      },
    ),
    ShaderPreset(
      name: 'Coarse Poster',
      values: {
        'size': 0.45,
        'contrast': 1.35,
        'softness': 0.35,
        'gridNoise': 0.1,
        'grainOverlay': 0.15,
        'colorBack': Color(0xFFFFFFFF),
      },
    ),
    ShaderPreset(
      name: 'Fine Magazine',
      values: {
        'size': 0.08,
        'contrast': 1.15,
        'softness': 0.8,
        'gridNoise': 0.05,
        'grainOverlay': 0.0,
        'colorBack': Color(0xFFF8FAFC),
      },
    ),
    ShaderPreset(
      name: 'Risograph Grain',
      values: {
        'size': 0.26,
        'contrast': 1.2,
        'softness': 0.65,
        'gridNoise': 0.55,
        'grainOverlay': 0.45,
        'colorBack': Color(0xFFF3ECE0),
      },
    ),
  ];

  @override
  void setUniforms(
    FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  }) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height);
    applyShaderParams(shader, params, paramValues);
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
    return withPaperNoiseTexture(
      (noise) => AnimatedSampler(
        (image, size, canvas) {
          shader.setImageSampler(0, image);
          shader.setImageSampler(1, noise);
          canvas.drawRect(
            Rect.fromLTWH(0, 0, size.width, size.height),
            Paint()..shader = shader,
          );
        },
        child: child ?? const SizedBox.expand(),
      ),
    );
  }

  @override
  Widget? childBuilder(BuildContext context) => const HalftoneDemoContent();
}

/// Colorful animated content for the halftone filter to print.
class HalftoneDemoContent extends StatefulWidget {
  const HalftoneDemoContent({super.key});

  @override
  State<HalftoneDemoContent> createState() => _HalftoneDemoContentState();
}

class _HalftoneDemoContentState extends State<HalftoneDemoContent> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _GradientBlobsPainter(_controller.value),
          child: child,
        );
      },
      child: const Center(
        child: Text(
          'CMYK',
          style: TextStyle(
            fontSize: 120,
            fontWeight: FontWeight.w900,
            color: Color(0xFF1a1a1a),
            letterSpacing: 8,
          ),
        ),
      ),
    );
  }
}

class _GradientBlobsPainter extends CustomPainter {
  _GradientBlobsPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final a = t * 2 * math.pi;
    final radius = size.shortestSide * 0.55;

    void blob(double cx, double cy, Color color) {
      final center = Offset(cx * size.width, cy * size.height);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    blob(
      0.25 + 0.15 * math.sin(a),
      0.35 + 0.12 * math.cos(a),
      const Color(0xFFE53935),
    );
    blob(
      0.75 + 0.12 * math.sin(a + 2.1),
      0.30 + 0.15 * math.cos(a + 2.1),
      const Color(0xFF1E88E5),
    );
    blob(
      0.50 + 0.18 * math.sin(a + 4.2),
      0.72 + 0.10 * math.cos(a + 4.2),
      const Color(0xFF43A047),
    );
    blob(
      0.30 + 0.10 * math.sin(a + 1.0),
      0.80 + 0.12 * math.cos(a + 3.0),
      const Color(0xFFFB8C00),
    );
  }

  @override
  bool shouldRepaint(_GradientBlobsPainter oldDelegate) => oldDelegate.t != t;
}
