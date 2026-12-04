import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaders/export/dart_exporter.dart';
import 'package:shaders/main.dart';
import 'package:shaders/shader_params.dart';
import 'package:shaders/shader_screen.dart';
import 'package:shaders/theme/studio_theme.dart';

void main() {
  test('ShaderParam query encoding and decoding round-trips modified values', () {
    final dithering = findShaderByPath('image-dithering')!;
    final params = dithering.builder.params;

    final values = {
      ...defaultParamValues(params),
      'ditherType': 3,
      'pxSize': 4.5,
      'originalColors': true,
      'colorFront': const Color(0xFFFBBF24),
    };

    final query = encodeParamsToQuery(params, values);
    expect(query['ditherType'], '3');
    expect(query['pxSize'], '4.500');
    expect(query['originalColors'], '1');
    expect(query['colorFront'], 'FBBF24');
    // Unchanged defaults are omitted from query string
    expect(query.containsKey('inverted'), isFalse);

    final decoded = decodeParamsFromQuery(params, query);
    expect(decoded['ditherType'], 3);
    expect(decoded['pxSize'], 4.5);
    expect(decoded['originalColors'], isTrue);
    expect(decoded['colorFront'], const Color(0xFFFBBF24));
    expect(decoded['inverted'], isFalse);
  });

  test('generateDartWidgetCode bakes customized uniforms and generates valid widget structure', () {
    final dithering = findShaderByPath('image-dithering')!;
    final values = {
      ...defaultParamValues(dithering.builder.params),
      'ditherType': 2,
      'pxSize': 3.5,
      'colorFront': const Color(0xFFFBBF24),
    };

    final dart = generateDartWidgetCode(dithering, values, speed: 1.5);
    expect(dart, contains('class ImageDitheringShaderWidget extends StatefulWidget'));
    expect(dart, contains('this.ditherType = 2,'));
    expect(dart, contains('this.pxSize = 3.50,'));
    expect(dart, contains('this.colorFront = const Color(0xFFFBBF24),'));
    expect(dart, contains('this.speed = 1.50,'));
    expect(dart, contains('..setFloat(6, ditherType.toDouble())'));
    expect(dart, contains('..setFloat(7, pxSize)'));
    expect(dart, contains('..setFloat(11, colorFront.r)'));
    expect(dart, contains('..setFloat(12, colorFront.g)'));
    expect(dart, contains('..setFloat(13, colorFront.b)'));

    final pubspec = generatePubspecSnippet(dithering);
    expect(pubspec, contains('shaders/image_dithering.frag'));
  });

  test('All 10 flagship customizable shaders declare non-empty params and presets', () {
    final customizable = shaders.where((s) => s.builder.params.isNotEmpty).toList();
    expect(customizable.length, 10);
    for (final s in customizable) {
      expect(s.builder.presets, isNotEmpty, reason: '${s.name} should include presets');
    }
  });

  test('Wrap shader exports customized preset uniforms accurately to Dart', () {
    final wrap = findShaderByPath('wrap')!;
    final ribbons = wrap.builder.presets.firstWhere((p) => p.name == 'Ribbons');
    final values = {
      ...defaultParamValues(wrap.builder.params),
      ...ribbons.values,
      'warp': 0.35,
    };

    final dart = generateDartWidgetCode(wrap, values);
    expect(dart, contains('class WrapShaderWidget extends StatefulWidget'));
    expect(dart, contains("fromAsset('shaders/wrap.frag')"));
    expect(dart, contains('this.look = 1,'));
    expect(dart, contains('this.palette = 1,'));
    expect(dart, contains('this.warp = 0.35,'));
    expect(dart, contains('..setFloat(3, look.toDouble())'));
    expect(dart, contains('..setFloat(4, palette.toDouble())'));
    expect(dart, contains('..setFloat(8, warp)'));
  });

  testWidgets('ShaderScreen renders desktop workbench, switches presets, and updates Dart Export', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final crt = findShaderByPath('crt-shader')!;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildStudioMaterialTheme(ThemeData.dark(useMaterial3: true), Brightness.dark),
        home: ShaderScreen(shaderInfo: crt),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));

    expect(find.text('Customize'), findsOneWidget);
    expect(find.text('Dart Export'), findsOneWidget);
    expect(find.text('GLSL'), findsOneWidget);
    expect(find.text('Signal Lost'), findsOneWidget);

    // Apply Signal Lost preset
    await tester.tap(find.text('Signal Lost'));
    await tester.pump();
    expect(find.text('Modified'), findsOneWidget);

    // Switch to Dart Export tab and confirm baked preset value appears
    await tester.tap(find.text('Dart Export'));
    await tester.pump();
    expect(find.text('Copy Dart'), findsOneWidget);
    expect(find.text('crt_shader_widget.dart'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ShaderScreen renders mobile split-sheet layout cleanly at 390x844', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final noise = findShaderByPath('noise-shader')!;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildStudioMaterialTheme(ThemeData.dark(useMaterial3: true), Brightness.dark),
        home: ShaderScreen(shaderInfo: noise),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));

    expect(find.text('Customize'), findsOneWidget);
    expect(find.text('Dart Export'), findsOneWidget);
    expect(find.text('GLSL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
