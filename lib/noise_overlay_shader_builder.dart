import 'dart:ui';

import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:material_ui/material_ui.dart';

import 'shader_builder.dart';
import 'shader_params.dart';

class NoiseOverlayShaderBuilder extends CustomShaderBuilder {
  const NoiseOverlayShaderBuilder();

  @override
  bool get requiresImageSampler => true;

  @override
  Duration? get animationDuration => null;

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'filmGrainIntensity',
      uniformName: 'filmGrainIntensity',
      uniformIndex: 2,
      label: 'Grain Intensity',
      min: 0.0,
      max: 1.0,
      step: 0.02,
      defaultValue: 0.2,
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(name: 'Subtle Film', values: {'filmGrainIntensity': 0.2}),
    ShaderPreset(name: 'ISO 3200', values: {'filmGrainIntensity': 0.65}),
    ShaderPreset(name: 'Clean', values: {'filmGrainIntensity': 0.0}),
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
    return Stack(
      children: [
        AnimatedSampler(
          (image, size, canvas) {
            shader.setImageSampler(0, image);
            canvas.drawRect(
              Rect.fromLTWH(0, 0, size.width, size.height),
              Paint()..shader = shader,
            );
          },
          child: child ?? const SizedBox(),
        ),
        const Center(
          child: Text(
            'Noise',
            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  @override
  Widget? childBuilder(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: ColoredBox(
          color: Colors.blue,
          child: SizedBox(
            width: 300,
            height: 200,
          ),
        ),
      ),
    );
  }
}
