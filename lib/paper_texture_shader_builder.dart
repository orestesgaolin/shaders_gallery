import 'dart:ui';

import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:material_ui/material_ui.dart';

import 'paper_noise_texture.dart';
import 'shader_builder.dart';
import 'shader_params.dart';

class PaperTextureShaderBuilder extends CustomShaderBuilder {
  const PaperTextureShaderBuilder();

  @override
  bool get requiresImageSampler => false;

  @override
  Duration? get animationDuration => null;

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'contrast',
      uniformName: 'u_contrast',
      uniformIndex: 3,
      label: 'Contrast',
      min: 0.05,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.3,
    ),
    FloatParam(
      key: 'roughness',
      uniformName: 'u_roughness',
      uniformIndex: 4,
      label: 'Roughness',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.4,
    ),
    FloatParam(
      key: 'fiber',
      uniformName: 'u_fiber',
      uniformIndex: 5,
      label: 'Fiber Grain',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.3,
    ),
    FloatParam(
      key: 'crumples',
      uniformName: 'u_crumples',
      uniformIndex: 6,
      label: 'Crumples',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.3,
    ),
    FloatParam(
      key: 'folds',
      uniformName: 'u_folds',
      uniformIndex: 7,
      label: 'Fold Creases',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.65,
    ),
    FloatParam(
      key: 'drops',
      uniformName: 'u_drops',
      uniformIndex: 8,
      label: 'Speckles',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.2,
    ),
    FloatParam(
      key: 'scale',
      uniformName: 'u_scale',
      uniformIndex: 9,
      label: 'Pattern Scale',
      min: 0.2,
      max: 1.5,
      step: 0.05,
      defaultValue: 0.6,
    ),
    ColorParam(
      key: 'colorFront',
      uniformName: 'u_colorFront',
      uniformIndex: 10,
      label: 'Crease Tint',
      defaultValue: Color(0xFF9FADBC),
    ),
    ColorParam(
      key: 'colorBack',
      uniformName: 'u_colorBack',
      uniformIndex: 13,
      label: 'Paper Stock',
      defaultValue: Color(0xFFFFFFFF),
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Cotton Archival',
      values: {
        'contrast': 0.3,
        'roughness': 0.4,
        'fiber': 0.3,
        'crumples': 0.3,
        'folds': 0.65,
        'drops': 0.2,
        'scale': 0.6,
        'colorFront': Color(0xFF9FADBC),
        'colorBack': Color(0xFFFFFFFF),
      },
    ),
    ShaderPreset(
      name: 'Warm Kraft',
      values: {
        'contrast': 0.45,
        'roughness': 0.6,
        'fiber': 0.55,
        'crumples': 0.4,
        'folds': 0.5,
        'drops': 0.35,
        'scale': 0.7,
        'colorFront': Color(0xFF8C6D46),
        'colorBack': Color(0xFFE7D8C0),
      },
    ),
    ShaderPreset(
      name: 'Blueprint',
      values: {
        'contrast': 0.35,
        'roughness': 0.3,
        'fiber': 0.4,
        'crumples': 0.45,
        'folds': 0.75,
        'drops': 0.1,
        'scale': 0.55,
        'colorFront': Color(0xFF60A5FA),
        'colorBack': Color(0xFF172554),
      },
    ),
    ShaderPreset(
      name: 'Charcoal Stock',
      values: {
        'contrast': 0.5,
        'roughness': 0.55,
        'fiber': 0.6,
        'crumples': 0.35,
        'folds': 0.45,
        'drops': 0.25,
        'scale': 0.65,
        'colorFront': Color(0xFF52525B),
        'colorBack': Color(0xFF18181B),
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
    return withPaperNoiseTexture(
      (noise) => AnimatedSampler(
        (image, size, canvas) {
          shader.setImageSampler(0, noise);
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
  Widget? childBuilder(BuildContext context) => null;
}
