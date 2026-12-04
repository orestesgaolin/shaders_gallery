import 'dart:ui';

import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaders/tv_test_screen.dart';

import 'shader_builder.dart';
import 'shader_params.dart';

class CrtShaderBuilder extends CustomShaderBuilder {
  const CrtShaderBuilder();

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'glitchStrength',
      uniformName: 'u_glitchStrength',
      uniformIndex: 3,
      label: 'Glitch Tear',
      min: 0.0,
      max: 2.0,
      step: 0.05,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'chromaSplit',
      uniformName: 'u_chromaSplit',
      uniformIndex: 4,
      label: 'RGB Split',
      min: 0.0,
      max: 3.0,
      step: 0.1,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'scanlineIntensity',
      uniformName: 'u_scanlineIntensity',
      uniformIndex: 5,
      label: 'Scanlines',
      min: 0.0,
      max: 0.9,
      step: 0.05,
      defaultValue: 0.25,
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Broadcast Tear',
      values: {'glitchStrength': 1.0, 'chromaSplit': 1.0, 'scanlineIntensity': 0.25},
    ),
    ShaderPreset(
      name: 'Subtle Monitor',
      values: {'glitchStrength': 0.2, 'chromaSplit': 0.4, 'scanlineIntensity': 0.2},
    ),
    ShaderPreset(
      name: 'Signal Lost',
      values: {'glitchStrength': 1.9, 'chromaSplit': 2.6, 'scanlineIntensity': 0.7},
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
    return AnimatedSampler((image, size, canvas) {
      if (requiresImageSampler) {
        shader.setImageSampler(0, image);
      }
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..shader = shader,
      );
    }, child: child ?? const SizedBox());
  }

  @override
  Widget? childBuilder(BuildContext context) {
    return const Center(child: TvTestScreen());
  }
}
