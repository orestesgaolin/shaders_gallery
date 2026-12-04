import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'shader_builder.dart';
import 'shader_params.dart';

class MeshParticlesShaderBuilder extends CustomShaderBuilder {
  const MeshParticlesShaderBuilder();

  @override
  bool get requiresImageSampler => false;

  @override
  bool get isCustomPainterOnly => true;

  @override
  Duration? get animationDuration => null;

  @override
  List<ShaderParam> get params => const [
    FloatParam(
      key: 'particleCount',
      uniformName: 'particleCount',
      uniformIndex: -1,
      label: 'Particle Count',
      min: 512,
      max: 4096,
      step: 256,
      defaultValue: 4096,
    ),
    FloatParam(
      key: 'curl',
      uniformName: 'curl',
      uniformIndex: -1,
      label: 'Orbit Curl',
      min: 0.0,
      max: 2.0,
      step: 0.1,
      defaultValue: 1.0,
    ),
    FloatParam(
      key: 'hueOffset',
      uniformName: 'hueOffset',
      uniformIndex: -1,
      label: 'Hue Shift',
      min: 0.0,
      max: 1.0,
      step: 0.02,
      defaultValue: 0.0,
    ),
    BoolParam(
      key: 'showGrid',
      uniformName: 'showGrid',
      uniformIndex: -1,
      label: 'Coordinate Grid',
      defaultValue: true,
    ),
  ];

  @override
  List<ShaderPreset> get presets => const [
    ShaderPreset(
      name: 'Nebula Default',
      values: {'particleCount': 4096.0, 'curl': 1.0, 'hueOffset': 0.0, 'showGrid': true},
    ),
    ShaderPreset(
      name: 'Starfield',
      values: {'particleCount': 1536.0, 'curl': 0.2, 'hueOffset': 0.42, 'showGrid': false},
    ),
    ShaderPreset(
      name: 'Solar Swarm',
      values: {'particleCount': 3072.0, 'curl': 1.7, 'hueOffset': 0.55, 'showGrid': true},
    ),
  ];

  @override
  void setUniforms(
    ui.FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  }) {
    // No-op: Mesh Particles renders via Canvas.drawVertices in Dart.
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
    final count = ((paramValues['particleCount'] as num?)?.round() ?? 4096).clamp(256, 4096);
    final curl = (paramValues['curl'] as num?)?.toDouble() ?? 1.0;
    final hueOffset = (paramValues['hueOffset'] as num?)?.toDouble() ?? 0.0;
    final showGrid = (paramValues['showGrid'] as bool?) ?? true;
    return CustomPaint(
      size: Size.infinite,
      painter: _MeshParticlesPainter(
        time: time,
        activeCount: count,
        curlScale: curl,
        hueOffset: hueOffset,
        showGrid: showGrid,
      ),
    );
  }

  @override
  Widget? childBuilder(BuildContext context) => null;
}

class _MeshParticlesPainter extends CustomPainter {
  final double time;
  final int activeCount;
  final double curlScale;
  final double hueOffset;
  final bool showGrid;

  _MeshParticlesPainter({
    required this.time,
    required this.activeCount,
    required this.curlScale,
    required this.hueOffset,
    required this.showGrid,
  });

  static const int maxParticleCount = 4096;
  static const int _seg = 12;
  static const int _vpp = 1 + 2 * _seg;
  static const int _ipp = _seg * 3 + _seg * 6;
  static const int _batchSize = 2048;
  static const double _innerR = 0.8;

  static final Float64List _pRadius = Float64List(maxParticleCount);
  static final Float64List _pAngle = Float64List(maxParticleCount);
  static final Float64List _pSpeed = Float64List(maxParticleCount);
  static final Float64List _pSize = Float64List(maxParticleCount);
  static final Float64List _pHue = Float64List(maxParticleCount);
  static final Float64List _pAlpha = Float64List(maxParticleCount);
  static final Float64List _pPhase = Float64List(maxParticleCount);

  static final Float64List _sCos = Float64List.fromList(
    List.generate(_seg, (i) => cos(i / _seg * 2 * pi)),
  );
  static final Float64List _sSin = Float64List.fromList(
    List.generate(_seg, (i) => sin(i / _seg * 2 * pi)),
  );

  static final Uint16List _batchIdx = _buildBatchIndices(_batchSize);

  static bool _initialized = false;

  static void _init() {
    if (_initialized) return;
    _initialized = true;
    final rng = Random(1337);
    for (var i = 0; i < maxParticleCount; i++) {
      _pRadius[i] = 0.05 + rng.nextDouble() * 0.95;
      _pAngle[i] = rng.nextDouble() * 2 * pi;
      _pSpeed[i] = 0.12 + rng.nextDouble() * 0.62;
      _pSize[i] = 6.0 + pow(rng.nextDouble(), 1.7).toDouble() * 30.0;
      _pHue[i] = 0.53 + rng.nextDouble() * 0.36;
      _pAlpha[i] = 0.16 + rng.nextDouble() * 0.52;
      _pPhase[i] = rng.nextDouble() * 2 * pi;
    }
  }

  static Uint16List _buildBatchIndices(int count) {
    final idx = Uint16List(count * _ipp);
    var ii = 0;
    for (var p = 0; p < count; p++) {
      final b = p * _vpp;
      for (var s = 0; s < _seg; s++) {
        final s1 = (s + 1) % _seg;
        idx[ii++] = b;
        idx[ii++] = b + 1 + s;
        idx[ii++] = b + 1 + s1;
        idx[ii++] = b + 1 + s;
        idx[ii++] = b + 1 + _seg + s;
        idx[ii++] = b + 1 + _seg + s1;
        idx[ii++] = b + 1 + s;
        idx[ii++] = b + 1 + _seg + s1;
        idx[ii++] = b + 1 + s1;
      }
    }
    return idx;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _init();
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF080E18),
    );
    if (showGrid) {
      _drawGrid(canvas, size);
    }
    _drawParticles(canvas, size);
  }

  void _drawParticles(Canvas canvas, Size size) {
    final t = time;
    final w = size.width;
    final h = size.height;
    final minSide = w < h ? w : h;
    final halfW = w * 0.5;
    final halfH = h * 0.5;
    final paint = Paint()..blendMode = BlendMode.plus;

    for (var batch = 0; batch < activeCount; batch += _batchSize) {
      final batchEnd = min(batch + _batchSize, activeCount);
      final count = batchEnd - batch;

      final pos = Float32List(count * _vpp * 2);
      final col = Int32List(count * _vpp);
      var vi = 0;
      var pidx = 0;

      for (var p = batch; p < batchEnd; p++) {
        final phase = _pPhase[p];
        final spd = _pSpeed[p];
        final angle = _pAngle[p] + t * spd;
        final orbit = _pRadius[p] * minSide * 0.46;
        final wobble = sin(phase + t * 1.37) * minSide * 0.045 * curlScale;
        final curl = cos(phase * 0.71 + t * 0.91) * minSide * 0.035 * curlScale;
        final pcx = halfW +
            cos(angle) * (orbit + wobble) +
            cos(angle * 2.13 + phase) * curl;
        final pcy = halfH +
            sin(angle * 0.86 + phase * 0.11) * (orbit + wobble) +
            sin(angle * 1.61 - phase) * curl;

        final pulse = 0.74 + 0.26 * sin(t * 2.2 + phase);
        final sz = _pSize[p] * pulse;

        final vAlpha = _pAlpha[p] * (0.78 + 0.22 * sin(t * 1.7 + phase));
        final vPhase = phase + t * spd;
        final sparkle = 0.5 + 0.5 * sin(vPhase * 3.0 + t * 4.2);

        final coreA = (vAlpha * (1.07 + sparkle * 0.08)).clamp(0.0, 1.0);
        final ringA = (vAlpha * (0.72 + sparkle * 0.08)).clamp(0.0, 1.0);

        final hue = (_pHue[p] + hueOffset + t * 0.015) % 1.0;
        final c = 0.76;
        final x = c * (1.0 - ((hue * 6.0) % 2.0 - 1.0).abs());
        final m = 1.0 - c;
        double cr, cg, cb;
        switch ((hue * 6.0).floor() % 6) {
          case 0:
            cr = c + m;
            cg = x + m;
            cb = m;
          case 1:
            cr = x + m;
            cg = c + m;
            cb = m;
          case 2:
            cr = m;
            cg = c + m;
            cb = x + m;
          case 3:
            cr = m;
            cg = x + m;
            cb = c + m;
          case 4:
            cr = x + m;
            cg = m;
            cb = c + m;
          default:
            cr = c + m;
            cg = m;
            cb = x + m;
        }

        final centerColor = _packArgb(cr, cg, cb, coreA);
        final innerColor = _packArgb(cr, cg, cb, ringA);

        pos[pidx++] = pcx;
        pos[pidx++] = pcy;
        col[vi++] = centerColor;

        final innerSz = sz * _innerR;
        for (var s = 0; s < _seg; s++) {
          pos[pidx++] = pcx + _sCos[s] * innerSz;
          pos[pidx++] = pcy + _sSin[s] * innerSz;
          col[vi++] = innerColor;
        }
        for (var s = 0; s < _seg; s++) {
          pos[pidx++] = pcx + _sCos[s] * sz;
          pos[pidx++] = pcy + _sSin[s] * sz;
          col[vi++] = 0;
        }
      }

      final idxCount = count * _ipp;
      final vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        pos,
        colors: col,
        indices: count == _batchSize
            ? _batchIdx
            : Uint16List.sublistView(_batchIdx, 0, idxCount),
      );

      canvas.drawVertices(vertices, BlendMode.src, paint);
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    const grid = 12;
    final stepX = size.width / grid;
    final stepY = size.height / grid;
    final gridPaint = Paint()
      ..color = const Color.fromARGB(36, 120, 156, 196)
      ..strokeWidth = 1;
    final borderPaint = Paint()
      ..color = const Color.fromARGB(80, 120, 156, 196)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (var i = 0; i <= grid; i++) {
      final x = (i * stepX).roundToDouble() + 0.5;
      final y = (i * stepY).roundToDouble() + 0.5;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    canvas.drawRect(
      Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
      borderPaint,
    );
  }

  static int _packArgb(double r, double g, double b, double a) {
    return ((a * 255).round().clamp(0, 255) << 24) |
        ((r * 255).round().clamp(0, 255) << 16) |
        ((g * 255).round().clamp(0, 255) << 8) |
        (b * 255).round().clamp(0, 255);
  }

  @override
  bool shouldRepaint(_MeshParticlesPainter old) =>
      old.time != time ||
      old.activeCount != activeCount ||
      old.curlScale != curlScale ||
      old.hueOffset != hueOffset ||
      old.showGrid != showGrid;
}
