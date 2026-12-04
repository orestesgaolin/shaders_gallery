import 'package:material_ui/material_ui.dart';
import 'dart:ui';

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

  /// Build the shader widget with the given metadata and optional child
  Widget buildShader(
    ShaderMetadata metadata,
    FragmentShader shader,
    Size size,
    double time,
    Widget? child,
  );

  Widget? childBuilder(BuildContext context);

  /// Whether this shader requires an image sampler
  bool get requiresImageSampler => true;

  /// Duration of the animation in seconds (null means unbounded/infinite)
  Duration? get animationDuration => const Duration(milliseconds: 1800);

  /// Set shader uniforms
  void setUniforms(FragmentShader shader, Size size, double time);
}
