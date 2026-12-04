import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shaders/distorted_motion_shader_builder.dart';
import 'package:shaders/main.dart';
import 'package:shaders/meta/meta_tag_manager.dart';
import 'package:shaders/rings_shader_builder.dart';
import 'package:shaders/widgets/shader_animation_view.dart';
import 'package:shaders/widgets/top_menu.dart';

void main() {
  test('MetaTagManager.getShaderImageUrl uses hyphenated filenames matching assets/screenshots', () {
    for (final shader in shaders) {
      final url = MetaTagManager.getShaderImageUrl(shader.path);
      expect(url, endsWith('/assets/screenshots/${shader.path}.png'));
      expect(
        File('assets/screenshots/${shader.path}.png').existsSync(),
        isTrue,
        reason: 'Expected screenshot file for ${shader.path}',
      );
    }
  });

  test('web/sitemap.xml includes every shader route in main.dart', () {
    final sitemap = File('web/sitemap.xml').readAsStringSync();
    for (final shader in shaders) {
      expect(
        sitemap,
        contains('/shader/${shader.path}</loc>'),
        reason: 'Missing ${shader.path} from web/sitemap.xml',
      );
    }
  });

  testWidgets('Compact TopMenu wires onPressed on GitHub button and renders version once', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ShadApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: const TopMenu(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final buttons = tester.widgetList<ShadButton>(find.byType(ShadButton)).toList();
    expect(buttons, hasLength(2));
    expect(buttons[0].onPressed, isNotNull);
    expect(buttons[1].onPressed, isNotNull);

    // Compact layout should have exactly one Text widget for the Flutter version.
    final textWidgets = tester.widgetList<Text>(find.descendant(of: find.byType(TopMenu), matching: find.byType(Text)));
    expect(textWidgets, hasLength(1));
  });

  testWidgets('RingsShaderBuilder mounts, handles tap/pan without assertion errors, and disposes cleanly', (
    WidgetTester tester,
  ) async {
    final ringsInfo = shaders.firstWhere((s) => s.builder is RingsShaderBuilder);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 300,
            child: ShaderAnimationView(shaderInfo: ringsInfo),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));

    // Tap and drag across the rings canvas.
    final center = tester.getCenter(find.byType(ShaderAnimationView));
    final gesture = await tester.startGesture(center);
    await tester.pump(const Duration(milliseconds: 32));
    await gesture.moveBy(const Offset(40, -20));
    await tester.pump(const Duration(milliseconds: 32));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 32));

    expect(tester.takeException(), isNull);
  });

  testWidgets('DistortedMotionShaderBuilder mounts, ticks, scrolls, and disposes cleanly', (
    WidgetTester tester,
  ) async {
    final motionInfo = shaders.firstWhere((s) => s.builder is DistortedMotionShaderBuilder);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: ShaderAnimationView(shaderInfo: motionInfo),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));

    await tester.drag(find.byType(ListView), const Offset(0, -150));
    await tester.pump(const Duration(milliseconds: 32));

    // Unmount and verify clean disposal (no leaked tickers/notifiers).
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
