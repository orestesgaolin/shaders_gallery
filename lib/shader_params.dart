import 'dart:ui';

enum ShaderCategory {
  imageFilters('Image Filters'),
  textures('Textures'),
  generative('Generative'),
  interactive('Interactive'),
  retroGlitch('Retro / Glitch');

  const ShaderCategory(this.label);
  final String label;
}

/// Declarative definition of a tunable shader parameter.
///
/// One [ShaderParam] list drives:
/// 1. Studio inspector controls (sliders, color pickers, segmented enums, toggles)
/// 2. Live GPU uniform binding via [applyShaderParams]
/// 3. URL query parameter serialization for shareable presets
/// 4. Accurate Dart widget export with current values baked in
sealed class ShaderParam {
  const ShaderParam({
    required this.key,
    required this.uniformName,
    required this.uniformIndex,
    required this.label,
  });

  final String key;
  final String uniformName;

  /// Starting float uniform index in [FragmentShader.setFloat], or -1 for
  /// non-GLSL Dart painters (e.g. Mesh Particles).
  final int uniformIndex;
  final String label;

  Object get defaultValue;

  /// Number of float uniform slots consumed (3 for vec3 colors, 1 otherwise).
  int get floatSlotCount => 1;

  String encodeValue(Object value);
  Object? decodeValue(String raw);
}

final class FloatParam extends ShaderParam {
  const FloatParam({
    required super.key,
    required super.uniformName,
    required super.uniformIndex,
    required super.label,
    required this.min,
    required this.max,
    required this.defaultValue,
    this.step = 0.05,
    this.unit,
  });

  final double min;
  final double max;
  final double step;
  final String? unit;

  @override
  final double defaultValue;

  @override
  String encodeValue(Object value) => (value as num).toDouble().toStringAsFixed(3);

  @override
  Object? decodeValue(String raw) {
    final parsed = double.tryParse(raw);
    if (parsed == null) return null;
    return parsed.clamp(min, max).toDouble();
  }
}

final class ColorParam extends ShaderParam {
  const ColorParam({
    required super.key,
    required super.uniformName,
    required super.uniformIndex,
    required super.label,
    required this.defaultValue,
  });

  @override
  final Color defaultValue;

  @override
  int get floatSlotCount => 3;

  @override
  String encodeValue(Object value) => colorToHex(value as Color, includeHash: false);

  @override
  Object? decodeValue(String raw) {
    final cleaned = raw.replaceFirst('#', '').trim();
    if (cleaned.length != 6) return null;
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed == null) return null;
    return Color(0xFF000000 | parsed);
  }
}

final class EnumParam extends ShaderParam {
  const EnumParam({
    required super.key,
    required super.uniformName,
    required super.uniformIndex,
    required super.label,
    required this.options,
    required this.defaultValue,
  });

  final List<String> options;

  @override
  final int defaultValue;

  @override
  String encodeValue(Object value) => (value as int).toString();

  @override
  Object? decodeValue(String raw) {
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < 0 || parsed >= options.length) return null;
    return parsed;
  }
}

final class BoolParam extends ShaderParam {
  const BoolParam({
    required super.key,
    required super.uniformName,
    required super.uniformIndex,
    required super.label,
    required this.defaultValue,
  });

  @override
  final bool defaultValue;

  @override
  String encodeValue(Object value) => (value as bool) ? '1' : '0';

  @override
  Object? decodeValue(String raw) {
    if (raw == '1' || raw == 'true') return true;
    if (raw == '0' || raw == 'false') return false;
    return null;
  }
}

class ShaderPreset {
  const ShaderPreset({
    required this.name,
    required this.values,
  });

  final String name;
  final Map<String, Object> values;
}

typedef ShaderParamValues = Map<String, Object>;

ShaderParamValues defaultParamValues(List<ShaderParam> params) {
  return {
    for (final param in params) param.key: param.defaultValue,
  };
}

bool areParamValuesModified(List<ShaderParam> params, ShaderParamValues values) {
  for (final param in params) {
    final current = values[param.key] ?? param.defaultValue;
    if (current != param.defaultValue) {
      return true;
    }
  }
  return false;
}

bool matchesPreset(ShaderPreset preset, ShaderParamValues values) {
  for (final entry in preset.values.entries) {
    final current = values[entry.key];
    if (current is double && entry.value is double) {
      if ((current - (entry.value as double)).abs() > 0.001) return false;
    } else if (current != entry.value) {
      return false;
    }
  }
  return true;
}

void applyShaderParams(
  FragmentShader shader,
  List<ShaderParam> params,
  ShaderParamValues values,
) {
  for (final param in params) {
    if (param.uniformIndex < 0) continue;
    final val = values[param.key] ?? param.defaultValue;
    switch (param) {
      case FloatParam():
        shader.setFloat(param.uniformIndex, (val as num).toDouble());
      case ColorParam():
        final c = val as Color;
        shader
          ..setFloat(param.uniformIndex, c.r)
          ..setFloat(param.uniformIndex + 1, c.g)
          ..setFloat(param.uniformIndex + 2, c.b);
      case EnumParam():
        shader.setFloat(param.uniformIndex, (val as int).toDouble());
      case BoolParam():
        shader.setFloat(param.uniformIndex, (val as bool) ? 1.0 : 0.0);
    }
  }
}

Map<String, String> encodeParamsToQuery(List<ShaderParam> params, ShaderParamValues values) {
  final out = <String, String>{};
  for (final param in params) {
    final val = values[param.key] ?? param.defaultValue;
    if (val != param.defaultValue) {
      out[param.key] = param.encodeValue(val);
    }
  }
  return out;
}

ShaderParamValues decodeParamsFromQuery(List<ShaderParam> params, Map<String, String> query) {
  final result = defaultParamValues(params);
  for (final param in params) {
    final raw = query[param.key];
    if (raw == null) continue;
    final decoded = param.decodeValue(raw);
    if (decoded != null) {
      result[param.key] = decoded;
    }
  }
  return result;
}

String colorToHex(Color color, {bool includeHash = true}) {
  final r = (color.r * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final g = (color.g * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final b = (color.b * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final hex = '$r$g$b'.toUpperCase();
  return includeHash ? '#$hex' : hex;
}
