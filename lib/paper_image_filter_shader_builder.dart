import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'shader_builder.dart';
import 'shader_params.dart';

/// Base builder for paper.design image-filter shaders (Image Dithering, Water).
///
/// Decodes a set of images once and binds them directly as shader textures;
/// cover-fit and crossfade happen inside the shader.
class PaperImageFilterShaderBuilder extends CustomShaderBuilder {
  const PaperImageFilterShaderBuilder({this.continuous = false});

  final bool continuous;

  static const _typeCycleSeconds = 3.0;
  static const _imageCycleSeconds = 6.0;
  static const _imageFadeSeconds = 0.7;

  static const _assetKeys = [
    'assets/images/starry_night.jpg',
    'assets/images/pearl_earring.jpg',
    'assets/images/great_wave.jpg',
  ];

  static final List<ui.Image?> _images = List<ui.Image?>.filled(_assetKeys.length, null);
  static bool _loadingStarted = false;
  static final ValueNotifier<int> _loadedCount = ValueNotifier<int>(0);

  static void _ensureLoading() {
    if (_loadingStarted) return;
    _loadingStarted = true;
    // Decode the first image immediately for fastest time-to-first-frame, then
    // warm the remaining two images in parallel in the background.
    _decode(_assetKeys[0]).then((first) {
      _images[0] = first;
      _loadedCount.value = _loadedCount.value + 1;
      for (var i = 1; i < _assetKeys.length; i++) {
        final idx = i;
        _decode(_assetKeys[idx]).then((img) {
          _images[idx] = img;
          _loadedCount.value = _loadedCount.value + 1;
        });
      }
    });
  }

  static Future<ui.Image> _decode(String key) async {
    final data = await rootBundle.load(key);
    final buffer = await ui.ImmutableBuffer.fromUint8List(data.buffer.asUint8List());
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    final ui.Image image;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      codec = await descriptor.instantiateCodec();
      final frame = await codec.getNextFrame();
      image = frame.image;
    } finally {
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (byteData == null) {
      return image;
    }
    final width = image.width;
    final height = image.height;
    image.dispose();

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      byteData.buffer.asUint8List(),
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  @override
  bool get requiresImageSampler => false;

  @override
  Duration? get animationDuration => null;

  @override
  double effectiveTime(double time, ShaderParamValues paramValues) {
    if (continuous) {
      return time;
    }
    final cyclePos = time % _imageCycleSeconds;
    if (cyclePos > _imageCycleSeconds - _imageFadeSeconds - 0.05) {
      return time;
    }
    // When a fixed dither matrix is chosen (ditherType != 0), the visual output
    // does not change at the 3s mode-cycle boundary — hold until the 6s fade.
    final ditherType = (paramValues['ditherType'] as int?) ?? 0;
    final step = ditherType == 0 ? _typeCycleSeconds : _imageCycleSeconds;
    return (time / step).floorToDouble() * step;
  }

  @override
  void setUniforms(
    ui.FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  }) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, effectiveTime(time, paramValues));
    applyShaderParams(shader, params, paramValues);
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
    _ensureLoading();
    final effTime = effectiveTime(time, paramValues);
    final paramSig = Object.hashAll(params.map((p) => paramValues[p.key] ?? p.defaultValue));

    if (_images[0] != null && _images[1] != null && _images[2] != null) {
      return _paint(shader, effTime, paramSig, _images.cast<ui.Image>());
    }

    return ValueListenableBuilder<int>(
      valueListenable: _loadedCount,
      builder: (context, loaded, _) {
        final first = _images[0];
        if (first == null) {
          return const SizedBox.expand();
        }
        final ready = <ui.Image>[first, _images[1] ?? first, _images[2] ?? first];
        return _paint(shader, effTime, paramSig ^ loaded, ready);
      },
    );
  }

  Widget _paint(ui.FragmentShader shader, double effectiveTime, int paramSig, List<ui.Image> images) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _ShaderQuadPainter(shader, effectiveTime, paramSig, images),
      ),
    );
  }

  @override
  Widget? childBuilder(BuildContext context) => null;
}

class ImageDitheringShaderBuilder extends PaperImageFilterShaderBuilder {
  const ImageDitheringShaderBuilder() : super(continuous: false);

  @override
  List<ShaderParam> get params => const [
    EnumParam(
      key: 'ditherType',
      uniformName: 'u_ditherType',
      uniformIndex: 6,
      label: 'Dither Matrix',
      options: ['Auto', 'Random', '2×2', '4×4', '8×8'],
      defaultValue: 0,
    ),
    FloatParam(
      key: 'pxSize',
      uniformName: 'u_pxSize',
      uniformIndex: 7,
      label: 'Pixel Size',
      min: 1.0,
      max: 8.0,
      step: 0.5,
      defaultValue: 2.0,
      unit: 'px',
    ),
    FloatParam(
      key: 'colorSteps',
      uniformName: 'u_colorSteps',
      uniformIndex: 8,
      label: 'Color Steps',
      min: 1.0,
      max: 6.0,
      step: 1.0,
      defaultValue: 2.0,
    ),
    BoolParam(
      key: 'originalColors',
      uniformName: 'u_originalColors',
      uniformIndex: 9,
      label: 'Original Colors',
      defaultValue: false,
    ),
    BoolParam(
      key: 'inverted',
      uniformName: 'u_inverted',
      uniformIndex: 10,
      label: 'Invert Luminance',
      defaultValue: false,
    ),
    ColorParam(
      key: 'colorFront',
      uniformName: 'u_colorFront',
      uniformIndex: 11,
      label: 'Foreground Ink',
      defaultValue: Color(0xFF94FFAF),
    ),
    ColorParam(
      key: 'colorBack',
      uniformName: 'u_colorBack',
      uniformIndex: 14,
      label: 'Background',
      defaultValue: Color(0xFF000C38),
    ),
    ColorParam(
      key: 'colorHighlight',
      uniformName: 'u_colorHighlight',
      uniformIndex: 17,
      label: 'Highlight',
      defaultValue: Color(0xFFEAFF94),
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Matrix Green',
      values: {
        'ditherType': 0,
        'pxSize': 2.0,
        'colorSteps': 2.0,
        'originalColors': false,
        'inverted': false,
        'colorFront': Color(0xFF94FFAF),
        'colorBack': Color(0xFF000C38),
        'colorHighlight': Color(0xFFEAFF94),
      },
    ),
    ShaderPreset(
      name: 'Newsprint',
      values: {
        'ditherType': 4,
        'pxSize': 2.5,
        'colorSteps': 2.0,
        'originalColors': false,
        'inverted': false,
        'colorFront': Color(0xFF18181B),
        'colorBack': Color(0xFFF4F1EA),
        'colorHighlight': Color(0xFF52525B),
      },
    ),
    ShaderPreset(
      name: 'Amber CRT',
      values: {
        'ditherType': 3,
        'pxSize': 3.5,
        'colorSteps': 2.0,
        'originalColors': false,
        'inverted': false,
        'colorFront': Color(0xFFFBBF24),
        'colorBack': Color(0xFF1A0F05),
        'colorHighlight': Color(0xFFFEF08A),
      },
    ),
    ShaderPreset(
      name: 'Retro Color',
      values: {
        'ditherType': 3,
        'pxSize': 3.0,
        'colorSteps': 4.0,
        'originalColors': true,
        'inverted': false,
      },
    ),
  ];
}

class WaterShaderBuilder extends PaperImageFilterShaderBuilder {
  const WaterShaderBuilder() : super(continuous: true);

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'size',
      uniformName: 'u_size',
      uniformIndex: 6,
      label: 'Wave Scale',
      min: 0.2,
      max: 2.5,
      step: 0.05,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'waves',
      uniformName: 'u_waves',
      uniformIndex: 7,
      label: 'Wave Distortion',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.3,
    ),
    FloatParam(
      key: 'caustic',
      uniformName: 'u_caustic',
      uniformIndex: 8,
      label: 'Caustic Bend',
      min: 0.0,
      max: 0.6,
      step: 0.02,
      defaultValue: 0.1,
    ),
    FloatParam(
      key: 'highlights',
      uniformName: 'u_highlights',
      uniformIndex: 9,
      label: 'Caustic Glow',
      min: 0.0,
      max: 0.4,
      step: 0.01,
      defaultValue: 0.07,
    ),
    FloatParam(
      key: 'layering',
      uniformName: 'u_layering',
      uniformIndex: 10,
      label: 'Layering',
      min: 0.0,
      max: 1.0,
      step: 0.05,
      defaultValue: 0.5,
    ),
    ColorParam(
      key: 'colorHighlight',
      uniformName: 'u_colorHighlight',
      uniformIndex: 11,
      label: 'Highlight Tint',
      defaultValue: Color(0xFFFFFFFF),
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Default',
      values: {
        'size': 1.0,
        'waves': 0.3,
        'caustic': 0.1,
        'highlights': 0.07,
        'layering': 0.5,
        'colorHighlight': Color(0xFFFFFFFF),
      },
    ),
    ShaderPreset(
      name: 'Calm Pool',
      values: {
        'size': 1.5,
        'waves': 0.15,
        'caustic': 0.06,
        'highlights': 0.12,
        'layering': 0.35,
        'colorHighlight': Color(0xFFBAE6FD),
      },
    ),
    ShaderPreset(
      name: 'Deep Storm',
      values: {
        'size': 0.65,
        'waves': 0.8,
        'caustic': 0.35,
        'highlights': 0.22,
        'layering': 0.85,
        'colorHighlight': Color(0xFF38BDF8),
      },
    ),
    ShaderPreset(
      name: 'Golden Sun',
      values: {
        'size': 1.15,
        'waves': 0.35,
        'caustic': 0.16,
        'highlights': 0.18,
        'layering': 0.6,
        'colorHighlight': Color(0xFFFDE68A),
      },
    ),
  ];
}

class _ShaderQuadPainter extends CustomPainter {
  _ShaderQuadPainter(this.shader, this.time, this.paramSignature, this.images);

  final ui.FragmentShader shader;
  final double time;
  final int paramSignature;
  final List<ui.Image> images;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < images.length; i++) {
      shader
        ..setFloat(3 + i, images[i].width / images[i].height)
        ..setImageSampler(i, images[i]);
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_ShaderQuadPainter oldDelegate) =>
      oldDelegate.time != time || oldDelegate.paramSignature != paramSignature;
}
