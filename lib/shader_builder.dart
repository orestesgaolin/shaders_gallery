import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'shader_params.dart';

class ShaderMetadata {
  final String assetKey;
  final String name;
  final String url;
  final String author;
  final DateTime dateAdded;

  const ShaderMetadata({
    required this.assetKey,
    required this.name,
    required this.url,
    required this.author,
    required this.dateAdded,
  });
}

abstract class CustomShaderBuilder {
  const CustomShaderBuilder();

  /// Build the shader widget with the given metadata, optional child, and
  /// current parameter values.
  Widget buildShader(
    ShaderMetadata metadata,
    FragmentShader shader,
    Size size,
    double time,
    Widget? child, {
    ShaderParamValues paramValues = const {},
  });

  Widget? childBuilder(BuildContext context);

  /// Declarative customizable parameters supported by this shader.
  List<ShaderParam> get params => const [];

  /// Named parameter presets shown in the Studio Customize panel.
  List<ShaderPreset> get presets => const [];

  /// Whether this shader requires an image sampler (AnimatedSampler).
  bool get requiresImageSampler => true;

  /// Duration of the animation (null means unbounded/continuous).
  Duration? get animationDuration => const Duration(milliseconds: 1800);

  /// Whether the Dart exporter should generate a Canvas.drawVertices painter
  /// rather than a FragmentProgram widget.
  bool get isCustomPainterOnly => false;

  /// Maps continuous animation [time] to the quantized time that actually
  /// affects rendered pixels. Non-continuous shaders (like Image Dithering)
  /// override this so [ShaderAnimationView] skips redundant uniform updates
  /// and repaints on idle frames.
  double effectiveTime(double time, ShaderParamValues paramValues) => time;

  /// Set shader uniforms for the current frame.
  void setUniforms(
    FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  });
}
