import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaders/main.dart';
import 'package:shaders/paper_image_filter_shader_builder.dart';
import 'package:shaders/shader_builder.dart';
import 'package:shaders/shader_params.dart';
import 'package:shaders/widgets/shader_animation_view.dart';

class _CountingDitheringBuilder extends ImageDitheringShaderBuilder {
  _CountingDitheringBuilder({required this.onUniforms, required this.onBuild});

  final VoidCallback onUniforms;
  final VoidCallback onBuild;

  @override
  void setUniforms(
    ui.FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  }) {
    onUniforms();
    super.setUniforms(shader, size, time, paramValues: paramValues);
  }

  @override
  Widget buildShader(
    ShaderMetadata metadata,
    ui.FragmentShader shader,
    Size size,
    double time,
    Widget? child, {
    ShaderParamValues paramValues = const {},
  }) {
    onBuild();
    return const SizedBox.expand();
  }
}

void main() {
  test('ImageDithering effectiveTime holds between mode/fade boundaries and skips 3s when fixed', () {
    const builder = ImageDitheringShaderBuilder();

    // Auto mode (ditherType = 0): holds at 0.0 until 3.0s, holds at 3.0 until 5.25s, continuous during fade.
    expect(builder.effectiveTime(0.5, const {'ditherType': 0}), 0.0);
    expect(builder.effectiveTime(2.9, const {'ditherType': 0}), 0.0);
    expect(builder.effectiveTime(3.1, const {'ditherType': 0}), 3.0);
    expect(builder.effectiveTime(5.0, const {'ditherType': 0}), 3.0);
    expect(builder.effectiveTime(5.5, const {'ditherType': 0}), 5.5);

    // Fixed mode (ditherType = 3): holds at 0.0 straight across 3.0s until fade window.
    expect(builder.effectiveTime(3.5, const {'ditherType': 3}), 0.0);
    expect(builder.effectiveTime(5.0, const {'ditherType': 3}), 0.0);
    expect(builder.effectiveTime(5.6, const {'ditherType': 3}), 5.6);
  });

  testWidgets('Image Dithering skips idle uniform uploads & widget builds across 300 frames (4.8s)', (
    WidgetTester tester,
  ) async {
    var uniformCallsAuto = 0;
    var buildCallsAuto = 0;

    final autoBuilder = _CountingDitheringBuilder(
      onUniforms: () => uniformCallsAuto++,
      onBuild: () => buildCallsAuto++,
    );

    final info = ShaderInfo(
      name: 'Image Dithering',
      assetKey: 'shaders/image_dithering.frag',
      description: 'Test',
      sourceUrl: 'https://example.com',
      githubSourcePath: 'lib/paper_image_filter_shader_builder.dart',
      author: 'test',
      dateAdded: DateTime(2026, 7, 3),
      builder: autoBuilder,
      path: 'image-dithering',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: ShaderAnimationView(
              shaderInfo: info,
              paramValues: const {'ditherType': 0},
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    // Pump 300 frames (4.8 seconds: crosses 3.0s mode change, stays before 5.25s fade)
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    // ignore: avoid_print
    print('Dithering Auto (300 frames / 4.8s): setUniforms=$uniformCallsAuto, buildShader=$buildCallsAuto');
    // Previously 300+; now only initial build + 1 boundary at 3.0s!
    expect(uniformCallsAuto, lessThanOrEqualTo(3));
    expect(buildCallsAuto, lessThanOrEqualTo(3));
  });

  testWidgets('Image Dithering with fixed dither matrix skips 3.0s repaint completely across 300 frames', (
    WidgetTester tester,
  ) async {
    var uniformCallsFixed = 0;
    var buildCallsFixed = 0;

    final fixedBuilder = _CountingDitheringBuilder(
      onUniforms: () => uniformCallsFixed++,
      onBuild: () => buildCallsFixed++,
    );

    final info = ShaderInfo(
      name: 'Image Dithering',
      assetKey: 'shaders/image_dithering.frag',
      description: 'Test',
      sourceUrl: 'https://example.com',
      githubSourcePath: 'lib/paper_image_filter_shader_builder.dart',
      author: 'test',
      dateAdded: DateTime(2026, 7, 3),
      builder: fixedBuilder,
      path: 'image-dithering',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: ShaderAnimationView(
              shaderInfo: info,
              paramValues: const {'ditherType': 3},
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    // ignore: avoid_print
    print('Dithering Fixed 4x4 (300 frames / 4.8s): setUniforms=$uniformCallsFixed, buildShader=$buildCallsFixed');
    expect(uniformCallsFixed, lessThanOrEqualTo(2));
    expect(buildCallsFixed, lessThanOrEqualTo(2));
  });
}
