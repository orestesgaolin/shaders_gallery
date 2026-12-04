import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'shader_builder.dart';
import 'shader_params.dart';

class NoiseShaderBuilder extends CustomShaderBuilder {
  const NoiseShaderBuilder();

  @override
  bool get requiresImageSampler => false;

  @override
  Duration? get animationDuration => null;

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'filmGrainIntensity',
      uniformName: 'filmGrainIntensity',
      uniformIndex: 3,
      label: 'Film Grain',
      min: 0.0,
      max: 0.6,
      step: 0.02,
      defaultValue: 0.1,
    ),
    FloatParam(
      key: 'frequency',
      uniformName: 'u_frequency',
      uniformIndex: 4,
      label: 'Wave Frequency',
      min: 1.0,
      max: 12.0,
      step: 0.5,
      defaultValue: 5.0,
    ),
    FloatParam(
      key: 'warp',
      uniformName: 'u_warp',
      uniformIndex: 5,
      label: 'Flow Warp',
      min: 0.2,
      max: 2.5,
      step: 0.1,
      defaultValue: 1.0,
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Default Lava',
      values: {'filmGrainIntensity': 0.1, 'frequency': 5.0, 'warp': 1.0},
    ),
    ShaderPreset(
      name: 'Fine Silk',
      values: {'filmGrainIntensity': 0.04, 'frequency': 2.5, 'warp': 0.5},
    ),
    ShaderPreset(
      name: 'Heavy Grain',
      values: {'filmGrainIntensity': 0.36, 'frequency': 8.5, 'warp': 1.9},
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
      ..setFloat(1, size.height)
      ..setFloat(2, time);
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
    return CustomPaint(
      size: Size.infinite,
      painter: _NoiseShaderPainter(shader),
    );
  }

  @override
  Widget? childBuilder(BuildContext context) => null;
}

class _NoiseShaderPainter extends CustomPainter {
  final FragmentShader shader;

  _NoiseShaderPainter(this.shader);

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
