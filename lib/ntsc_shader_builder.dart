import 'dart:ui';

import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaders/tv_test_screen.dart';

import 'shader_builder.dart';
import 'shader_params.dart';

class NtscShaderBuilder extends CustomShaderBuilder {
  const NtscShaderBuilder();

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'brightness',
      uniformName: 'u_brightness',
      uniformIndex: 3,
      label: 'Brightness',
      min: 0.5,
      max: 1.8,
      step: 0.05,
      defaultValue: 1.1,
    ),
    FloatParam(
      key: 'saturation',
      uniformName: 'u_saturation',
      uniformIndex: 4,
      label: 'Chroma Saturation',
      min: 0.0,
      max: 1.5,
      step: 0.05,
      defaultValue: 0.6,
    ),
    FloatParam(
      key: 'blur',
      uniformName: 'u_blur',
      uniformIndex: 5,
      label: 'Luma Blur',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.7,
    ),
    FloatParam(
      key: 'interference',
      uniformName: 'u_interference',
      uniformIndex: 6,
      label: 'RF Interference',
      min: 0.0,
      max: 3.0,
      step: 0.1,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'curvature',
      uniformName: 'u_curvature',
      uniformIndex: 7,
      label: 'Tube Curvature',
      min: 0.0,
      max: 0.3,
      step: 0.02,
      defaultValue: 0.1,
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Vintage Broadcast',
      values: {'brightness': 1.1, 'saturation': 0.6, 'blur': 0.7, 'interference': 1.0, 'curvature': 0.1},
    ),
    ShaderPreset(
      name: 'Vivid VHS',
      values: {'brightness': 1.25, 'saturation': 1.15, 'blur': 0.45, 'interference': 0.5, 'curvature': 0.06},
    ),
    ShaderPreset(
      name: 'Heavy Static',
      values: {'brightness': 0.95, 'saturation': 0.4, 'blur': 0.95, 'interference': 2.7, 'curvature': 0.22},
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
    return AnimatedSampler(
      (image, size, canvas) {
        if (requiresImageSampler) {
          shader.setImageSampler(0, image);
        }
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Paint()..shader = shader,
        );
      },
      child: child ?? const SizedBox(),
    );
  }

  @override
  Widget? childBuilder(BuildContext context) {
    return const Center(child: TvTestScreen());
  }
}
