import 'package:material_ui/material_ui.dart';

import '../theme/studio_theme.dart';

/// Lightweight single-pass syntax highlighter for Dart, GLSL, and YAML.
TextSpan highlightCodeSpan(String source, StudioColors colors, {double fontSize = 12}) {
  final baseStyle = studioMonoStyle(colors, fontSize: fontSize, color: colors.text);
  final tokenRegex = RegExp(
    r'(\/\/[^\n]*|#[^\n]*)'
    r"|('[^']*')"
    r'|\b(import|class|extends|with|final|const|late|void|return|if|else|for|super|this|required|override|uniform|out|in|precision|mediump|highp|true|false|null|throw)\b'
    r'|\b(StatefulWidget|State|Widget|BuildContext|CustomPainter|Canvas|Size|Paint|Color|Offset|Rect|AnimationController|AnimatedBuilder|CustomPaint|AnimatedSampler|SingleTickerProviderStateMixin|Duration|FragmentProgram|FragmentShader|SizedBox|double|int|bool|String|vec2|vec3|vec4|mat2|mat3|float|sampler2D)\b'
    r'|\b(0x[0-9A-Fa-f]+|\d+\.\d+|\d+)\b',
  );

  final spans = <TextSpan>[];
  var last = 0;

  for (final match in tokenRegex.allMatches(source)) {
    if (match.start > last) {
      spans.add(TextSpan(text: source.substring(last, match.start)));
    }
    final text = match.group(0)!;
    Color color;
    FontStyle? fontStyle;
    if (match.group(1) != null) {
      color = colors.codeCmt;
      fontStyle = FontStyle.italic;
    } else if (match.group(2) != null) {
      color = colors.codeStr;
    } else if (match.group(3) != null) {
      color = colors.codeKw;
    } else if (match.group(4) != null) {
      color = colors.codeType;
    } else {
      color = colors.codeNum;
    }
    spans.add(
      TextSpan(
        text: text,
        style: TextStyle(color: color, fontStyle: fontStyle),
      ),
    );
    last = match.end;
  }

  if (last < source.length) {
    spans.add(TextSpan(text: source.substring(last)));
  }

  return TextSpan(style: baseStyle, children: spans);
}
