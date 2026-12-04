import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaders/fullscreen_shader_widget.dart';
import 'package:shaders/main.dart';
import 'package:shaders/shader_builder.dart';
import 'package:shaders/shader_params.dart';
import 'package:shaders/widgets/shader_animation_view.dart';

class _SpyShaderBuilder extends CustomShaderBuilder {
  _SpyShaderBuilder({
    required this.animationDuration,
    this.onChildBuild,
    this.onSetUniforms,
    this.onBuildShader,
  });

  @override
  final Duration? animationDuration;
  final VoidCallback? onChildBuild;
  final void Function(double time)? onSetUniforms;
  final void Function(Widget? child)? onBuildShader;

  @override
  bool get requiresImageSampler => false;

  @override
  void setUniforms(
    FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  }) {
    onSetUniforms?.call(time);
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
    onBuildShader?.call(child);
    return child ?? const SizedBox.expand();
  }

  @override
  Widget? childBuilder(BuildContext context) {
    onChildBuild?.call();
    return const SizedBox(key: ValueKey('spy-child'));
  }
}

ShaderInfo _makeShaderInfo(CustomShaderBuilder builder, {String assetKey = 'shaders/clearly_bug_shader.frag'}) {
  return ShaderInfo(
    name: 'Spy Shader',
    assetKey: assetKey,
    description: 'Test shader',
    sourceUrl: 'https://example.com',
    githubSourcePath: 'lib/common_shader_builder.dart',
    author: 'test',
    dateAdded: DateTime(2026, 1, 1),
    builder: builder,
    path: 'spy-shader',
  );
}

void main() {
  testWidgets('ShaderAnimationView does not recreate ShaderBuilder or childBuilder per frame (bounded)', (
    WidgetTester tester,
  ) async {
    int childBuildCount = 0;
    final recordedTimes = <double>[];
    final seenChildren = <Widget?>{};
    final seenShaderBuilders = <ShaderBuilder>{};

    final builder = _SpyShaderBuilder(
      animationDuration: const Duration(milliseconds: 1800),
      onChildBuild: () => childBuildCount++,
      onSetUniforms: recordedTimes.add,
      onBuildShader: seenChildren.add,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: ShaderAnimationView(shaderInfo: _makeShaderInfo(builder)),
          ),
        ),
      ),
    );

    // Let ShaderBuilder load the FragmentProgram asset.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    // Pump 60 animation frames (~1 second).
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final sb = tester.widget<ShaderBuilder>(find.byType(ShaderBuilder));
      seenShaderBuilders.add(sb);
    }

    // Verify animation actually ticked across all 60 frames and produced bounded 0..1 curve values.
    expect(recordedTimes.length, greaterThanOrEqualTo(60));
    expect(recordedTimes.any((t) => t > 0.0 && t <= 1.0), isTrue);
    expect(recordedTimes.every((t) => t >= 0.0 && t <= 1.0), isTrue);

    // Print metrics so before/after runs are clearly visible.
    // ignore: avoid_print
    print(
      'ShaderAnimationView (bounded, 60 frames): '
      'frames=${recordedTimes.length}, '
      'ShaderBuilder instances=${seenShaderBuilders.length}, '
      'childBuilder calls=$childBuildCount, '
      'unique child instances=${seenChildren.length}',
    );

    // Prove no per-frame ShaderBuilder or childBuilder allocations occur.
    expect(seenShaderBuilders.length, 1);
    expect(childBuildCount, 1);
    expect(seenChildren.length, 1);
  });

  testWidgets('FullscreenShaderWidget does not recreate ShaderBuilder or childBuilder per frame', (
    WidgetTester tester,
  ) async {
    int childBuildCount = 0;
    final recordedTimes = <double>[];
    final seenShaderBuilders = <ShaderBuilder>{};

    final builder = _SpyShaderBuilder(
      animationDuration: null,
      onChildBuild: () => childBuildCount++,
      onSetUniforms: recordedTimes.add,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: FullscreenShaderWidget(shaderInfo: _makeShaderInfo(builder)),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final sb = tester.widget<ShaderBuilder>(find.byType(ShaderBuilder));
      seenShaderBuilders.add(sb);
    }

    expect(recordedTimes.length, greaterThanOrEqualTo(60));
    expect(recordedTimes.last, greaterThan(recordedTimes.first));

    // ignore: avoid_print
    print(
      'FullscreenShaderWidget (unbounded, 60 frames): '
      'frames=${recordedTimes.length}, '
      'ShaderBuilder instances=${seenShaderBuilders.length}, '
      'childBuilder calls=$childBuildCount',
    );

    expect(seenShaderBuilders.length, 1);
    expect(childBuildCount, 1);
  });

  testWidgets('ShaderAnimationView reconfigures controller cleanly when shaderInfo changes', (
    WidgetTester tester,
  ) async {
    final boundedTimes = <double>[];
    final unboundedTimes = <double>[];

    final boundedBuilder = _SpyShaderBuilder(
      animationDuration: const Duration(milliseconds: 1800),
      onSetUniforms: boundedTimes.add,
    );
    final unboundedBuilder = _SpyShaderBuilder(
      animationDuration: null,
      onSetUniforms: unboundedTimes.add,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: ShaderAnimationView(
              shaderInfo: _makeShaderInfo(boundedBuilder, assetKey: 'shaders/crt_shader.frag'),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(boundedTimes, isNotEmpty);

    // Switch to an unbounded shader in-place.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: ShaderAnimationView(
              shaderInfo: _makeShaderInfo(unboundedBuilder, assetKey: 'shaders/clearly_bug_shader.frag'),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    // Unbounded animation reports elapsed seconds (> 1.0 after 2 seconds).
    expect(unboundedTimes.any((t) => t > 1.5), isTrue);
  });
}
