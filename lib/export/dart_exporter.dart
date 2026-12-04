import 'dart:ui';

import '../main.dart';
import '../shader_params.dart';

String toPascalCase(String slug) {
  return slug
      .split(RegExp(r'[-_\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join();
}

String toSnakeCase(String slug) => slug.replaceAll('-', '_');

String dartExportFileName(ShaderInfo info) => '${toSnakeCase(info.path)}_widget.dart';

String glslExportFileName(ShaderInfo info) => info.assetKey.split('/').last;

/// Generates a self-contained Flutter widget in Dart with the user's current
/// parameter values baked in as constructor defaults.
String generateDartWidgetCode(
  ShaderInfo info,
  ShaderParamValues values, {
  double speed = 1.0,
}) {
  final builder = info.builder;
  final className = '${toPascalCase(info.path)}ShaderWidget';
  final params = builder.params;

  if (builder.isCustomPainterOnly) {
    return _generateCustomPainterExport(info, className, params, values, speed: speed);
  }

  final hasTimeUniform = !params.any((p) => p.uniformIndex == 2) &&
      info.path != 'halftone-cmyk' &&
      info.path != 'noise-overlay-shader' &&
      info.path != 'distorted-motion';
  final usesImageSampler = builder.requiresImageSampler;
  final boundedDuration = builder.animationDuration;

  final ctorParams = <String>[
    '    super.key,',
    if (usesImageSampler) '    required this.child,',
    for (final p in params) '    this.${p.key} = ${_dartDefaultLiteral(p, values[p.key] ?? p.defaultValue)},',
    if (hasTimeUniform) '    this.speed = ${speed.toStringAsFixed(2)},',
  ];

  final fieldDecls = <String>[
    if (usesImageSampler) '  final Widget child;',
    for (final p in params) '  final ${_dartType(p)} ${p.key};',
    if (hasTimeUniform) '  final double speed;',
  ];

  List<String> buildUniformLines({required String prefix}) {
    final lines = <String>[
      'shader',
      '  ..setFloat(0, size.width)',
      '  ..setFloat(1, size.height)',
      if (hasTimeUniform) '  ..setFloat(2, time)',
    ];

    for (final p in params) {
      if (p.uniformIndex < 0) continue;
      final ref = '$prefix${p.key}';
      switch (p) {
        case FloatParam():
          lines.add('  ..setFloat(${p.uniformIndex}, $ref) // ${p.uniformName}');
        case ColorParam():
          lines.add('  ..setFloat(${p.uniformIndex}, $ref.r) // ${p.uniformName}.r');
          lines.add('  ..setFloat(${p.uniformIndex + 1}, $ref.g) // ${p.uniformName}.g');
          lines.add('  ..setFloat(${p.uniformIndex + 2}, $ref.b) // ${p.uniformName}.b');
        case EnumParam():
          lines.add('  ..setFloat(${p.uniformIndex}, $ref.toDouble()) // ${p.uniformName}');
        case BoolParam():
          lines.add('  ..setFloat(${p.uniformIndex}, $ref ? 1.0 : 0.0) // ${p.uniformName}');
      }
    }
    return lines;
  }

  final buffer = StringBuffer()
    ..writeln("import 'dart:ui' as ui;")
    ..writeln("import 'package:flutter/widgets.dart';")
    ..writeln(usesImageSampler ? "import 'package:flutter_shaders/flutter_shaders.dart';" : '')
    ..writeln()
    ..writeln('/// Self-contained widget for ${info.name} by ${info.author}.')
    ..writeln('/// Exported from Shaders Gallery with your customized values baked in.')
    ..writeln('class $className extends StatefulWidget {')
    ..writeln('  const $className({')
    ..writeln(ctorParams.join('\n'))
    ..writeln('  });')
    ..writeln()
    ..writeln(fieldDecls.join('\n'))
    ..writeln()
    ..writeln('  @override')
    ..writeln('  State<$className> createState() => _${className}State();')
    ..writeln('}')
    ..writeln()
    ..writeln('class _${className}State extends State<$className>')
    ..writeln('    with SingleTickerProviderStateMixin {')
    ..writeln('  late final AnimationController _controller;')
    ..writeln('  ui.FragmentProgram? _program;')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  void initState() {')
    ..writeln('    super.initState();')
    ..writeln('    _controller = AnimationController(')
    ..writeln('      vsync: this,')
    ..writeln(
      boundedDuration != null
          ? '      duration: const Duration(milliseconds: ${boundedDuration.inMilliseconds}),'
          : '      duration: const Duration(seconds: 3600),',
    )
    ..writeln(boundedDuration != null ? '    )..repeat(reverse: true);' : '    )..repeat();')
    ..writeln("    ui.FragmentProgram.fromAsset('${info.assetKey}').then((program) {")
    ..writeln('      if (mounted) setState(() => _program = program);')
    ..writeln('    });')
    ..writeln('  }')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  void dispose() {')
    ..writeln('    _controller.dispose();')
    ..writeln('    super.dispose();')
    ..writeln('  }')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  Widget build(BuildContext context) {')
    ..writeln('    final program = _program;')
    ..writeln('    if (program == null) return ${usesImageSampler ? 'widget.child' : 'const SizedBox.expand()'};')
    ..writeln()
    ..writeln('    return AnimatedBuilder(')
    ..writeln('      animation: _controller,')
    ..writeln(usesImageSampler ? '      child: widget.child,' : '      builder: (context, _) {')
    ..writeln(usesImageSampler ? '      builder: (context, child) {' : '')
    ..writeln(
      hasTimeUniform
          ? boundedDuration != null
              ? '        final time = _controller.value * widget.speed;'
              : '        final time = _controller.value * 3600.0 * widget.speed;'
          : '        const time = 0.0;',
    )
    ..writeln('        final shader = program.fragmentShader();');

  if (usesImageSampler) {
    final samplerUniforms = buildUniformLines(prefix: 'widget.').map((l) => '            $l').join('\n');
    buffer
      ..writeln('        return AnimatedSampler(')
      ..writeln('          (image, size, canvas) {')
      ..writeln(samplerUniforms)
      ..writeln('              ..setImageSampler(0, image);')
      ..writeln('            canvas.drawRect(Offset.zero & size, Paint()..shader = shader);')
      ..writeln('          },')
      ..writeln('          child: child!,')
      ..writeln('        );');
  } else {
    final painterArgs = params.map((p) => '            ${p.key}: widget.${p.key},').join('\n');
    buffer
      ..writeln('        return CustomPaint(')
      ..writeln('          size: Size.infinite,')
      ..writeln('          painter: _${className}Painter(')
      ..writeln('            shader: shader,')
      ..writeln('            time: time,')
      ..writeln(painterArgs)
      ..writeln('          ),')
      ..writeln('        );');
  }

  buffer
    ..writeln('      },')
    ..writeln('    );')
    ..writeln('  }')
    ..writeln('}');

  if (!usesImageSampler) {
    final painterParams = params.map((p) => '    required this.${p.key},').join('\n');
    final painterFields = params.map((p) => '  final ${_dartType(p)} ${p.key};').join('\n');
    final painterUniforms = buildUniformLines(prefix: '').map((l) => '    $l').join('\n');
    buffer
      ..writeln()
      ..writeln('class _${className}Painter extends CustomPainter {')
      ..writeln('  _${className}Painter({')
      ..writeln('    required this.shader,')
      ..writeln('    required this.time,')
      ..writeln(painterParams)
      ..writeln('  });')
      ..writeln()
      ..writeln('  final ui.FragmentShader shader;')
      ..writeln('  final double time;')
      ..writeln(painterFields)
      ..writeln()
      ..writeln('  @override')
      ..writeln('  void paint(Canvas canvas, Size size) {')
      ..writeln('$painterUniforms;')
      ..writeln('    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);')
      ..writeln('  }')
      ..writeln()
      ..writeln('  @override')
      ..writeln('  bool shouldRepaint(_${className}Painter old) => true;')
      ..writeln('}');
  }

  return buffer.toString().replaceAll('\n\n\n', '\n\n');
}

String _generateCustomPainterExport(
  ShaderInfo info,
  String className,
  List<ShaderParam> params,
  ShaderParamValues values, {
  required double speed,
}) {
  final count = ((values['particleCount'] as num?)?.round() ?? 4096);
  final curl = ((values['curl'] as num?)?.toDouble() ?? 1.0).toStringAsFixed(2);
  final hue = ((values['hueOffset'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2);
  final grid = (values['showGrid'] as bool?) ?? true;

  return '''import 'package:flutter/widgets.dart';
import 'package:shaders/mesh_particles_shader_builder.dart';
import 'package:shaders/shader_builder.dart';

/// Configured wrapper for ${info.name} (Canvas.drawVertices).
/// Exported from Shaders Gallery with your customized settings baked in.
class $className extends StatefulWidget {
  const $className({
    super.key,
    this.particleCount = $count,
    this.curl = $curl,
    this.hueOffset = $hue,
    this.showGrid = $grid,
    this.speed = ${speed.toStringAsFixed(2)},
  });

  final int particleCount;
  final double curl;
  final double hueOffset;
  final bool showGrid;
  final double speed;

  @override
  State<$className> createState() => _${className}State();
}

class _${className}State extends State<$className>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final time = _controller.value * 3600.0 * widget.speed;
        return MeshParticlesShaderBuilder().buildShader(
          ShaderMetadata(
            assetKey: '${info.assetKey}',
            name: '${info.name}',
            url: '${info.sourceUrl}',
            author: '${info.author}',
            dateAdded: DateTime(${info.dateAdded.year}, ${info.dateAdded.month}, ${info.dateAdded.day}),
          ),
          // Unused for drawVertices painter; see full source on GitHub:
          // ${info.githubSourceUrl}
          throw UnimplementedError('Copy _MeshParticlesPainter from GitHub for standalone use'),
          MediaQuery.sizeOf(context),
          time,
          null,
          paramValues: {
            'particleCount': widget.particleCount.toDouble(),
            'curl': widget.curl,
            'hueOffset': widget.hueOffset,
            'showGrid': widget.showGrid,
          },
        );
      },
    );
  }
}''';
}

String generatePubspecSnippet(ShaderInfo info) {
  final cls = '${toPascalCase(info.path)}ShaderWidget';
  final needsFlutterShaders = info.builder.requiresImageSampler;
  final depSection = needsFlutterShaders
      ? '''dependencies:
  flutter:
    sdk: flutter
  flutter_shaders: ^0.1.3

'''
      : '';
  return '''# 1. Add the shader asset to your pubspec.yaml:
${depSection}flutter:
  shaders:
    - ${info.assetKey}

# 2. Save the GLSL source (from the GLSL tab) to:
#    ${info.assetKey}
#
# 3. Drop $cls into your widget tree:
#    const SizedBox(
#      width: 360,
#      height: 240,
#      child: $cls(${needsFlutterShaders ? 'child: MyWidget()' : ''}),
#    )''';
}

String _dartType(ShaderParam p) {
  return switch (p) {
    FloatParam() => 'double',
    ColorParam() => 'Color',
    EnumParam() => 'int',
    BoolParam() => 'bool',
  };
}

String _dartDefaultLiteral(ShaderParam p, Object value) {
  return switch (p) {
    FloatParam() => (value as num).toDouble().toStringAsFixed(2),
    ColorParam() => 'const Color(0xFF${colorToHex(value as Color, includeHash: false)})',
    EnumParam() => '$value',
    BoolParam() => '${value as bool}',
  };
}
