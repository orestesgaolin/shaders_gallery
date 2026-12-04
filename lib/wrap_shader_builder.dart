import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'shader_builder.dart';
import 'shader_params.dart';

class WrapShaderBuilder extends CustomShaderBuilder {
  const WrapShaderBuilder();

  @override
  bool get requiresImageSampler => false;

  @override
  Duration? get animationDuration => null;

  @override
  List<ShaderParam> get params => const [
    EnumParam(
      key: 'look',
      uniformName: 'u_look',
      uniformIndex: 3,
      label: 'Look',
      options: ['Arcs', 'Ribbons', 'Rainbow'],
      defaultValue: 0,
    ),
    EnumParam(
      key: 'palette',
      uniformName: 'u_palette',
      uniformIndex: 4,
      label: 'Palette',
      options: ['Violet', 'Lime', 'Prism', 'Custom'],
      defaultValue: 0,
    ),
    FloatParam(
      key: 'heat',
      uniformName: 'u_heat',
      uniformIndex: 5,
      label: 'Heat',
      min: 0.3,
      max: 1.6,
      step: 0.05,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'scale',
      uniformName: 'u_scale',
      uniformIndex: 6,
      label: 'Scale',
      min: 0.5,
      max: 2.0,
      step: 0.05,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'turn',
      uniformName: 'u_turn',
      uniformIndex: 7,
      label: 'Turn',
      min: -180.0,
      max: 180.0,
      step: 5.0,
      defaultValue: 0.0,
      unit: '°',
    ),
    FloatParam(
      key: 'warp',
      uniformName: 'u_warp',
      uniformIndex: 8,
      label: 'Warp',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.0,
    ),
    FloatParam(
      key: 'grain',
      uniformName: 'u_grain',
      uniformIndex: 9,
      label: 'Film Grain',
      min: 0.0,
      max: 2.0,
      step: 0.05,
      defaultValue: 1.0,
    ),
    BoolParam(
      key: 'mirror',
      uniformName: 'u_mirror',
      uniformIndex: 10,
      label: 'Mirror Source',
      defaultValue: true,
    ),
    ColorParam(
      key: 'colorCold',
      uniformName: 'u_colorCold',
      uniformIndex: 11,
      label: 'Custom Cold',
      defaultValue: Color(0xFF1C1C1C),
    ),
    ColorParam(
      key: 'colorMid',
      uniformName: 'u_colorMid',
      uniformIndex: 14,
      label: 'Custom Mid',
      defaultValue: Color(0xFF4D44C4),
    ),
    ColorParam(
      key: 'colorHot',
      uniformName: 'u_colorHot',
      uniformIndex: 17,
      label: 'Custom Hot',
      defaultValue: Color(0xFFC2EFE4),
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Arcs',
      values: {
        'look': 0,
        'palette': 0,
        'heat': 1.0,
        'scale': 1.0,
        'turn': 0.0,
        'warp': 0.0,
        'grain': 1.0,
        'mirror': true,
      },
    ),
    ShaderPreset(
      name: 'Ribbons',
      values: {
        'look': 1,
        'palette': 1,
        'heat': 1.0,
        'scale': 1.0,
        'turn': 0.0,
        'warp': 0.0,
        'grain': 1.0,
        'mirror': true,
      },
    ),
    ShaderPreset(
      name: 'Rainbow',
      values: {
        'look': 2,
        'palette': 2,
        'heat': 1.0,
        'scale': 1.0,
        'turn': 0.0,
        'warp': 0.0,
        'grain': 1.0,
        'mirror': true,
      },
    ),
    ShaderPreset(
      name: 'Prism Arcs',
      values: {
        'look': 0,
        'palette': 2,
        'heat': 1.15,
        'scale': 1.0,
        'turn': 0.0,
        'warp': 0.0,
        'grain': 1.0,
        'mirror': true,
      },
    ),
    ShaderPreset(
      name: 'Violet Ribbons',
      values: {
        'look': 1,
        'palette': 0,
        'heat': 1.0,
        'scale': 1.0,
        'turn': 0.0,
        'warp': 0.2,
        'grain': 1.0,
        'mirror': true,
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
    return CustomPaint(
      size: Size.infinite,
      painter: _WrapShaderPainter(shader),
    );
  }

  @override
  Widget? childBuilder(BuildContext context) => null;
}

class _WrapShaderPainter extends CustomPainter {
  const _WrapShaderPainter(this.shader);
  final FragmentShader shader;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(covariant _WrapShaderPainter oldDelegate) => true;
}
