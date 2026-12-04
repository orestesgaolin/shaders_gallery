import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'main.dart';
import 'shader_params.dart';
import 'theme/studio_theme.dart';
import 'widgets/studio_inspector.dart';
import 'widgets/studio_transport_bar.dart';
import 'widgets/widgets.dart';

/// Interactive Shader Studio screen.
///
/// Desktop (>= 900px): Locked workbench with full-bleed stage on the left and a
/// 390px docked inspector (Customize / Dart Export / GLSL) on the right.
/// Mobile (< 900px): Interactive stage on top (44% height) + scrollable
/// bottom inspector sheet below.
class ShaderScreen extends StatefulWidget {
  const ShaderScreen({
    super.key,
    required this.shaderInfo,
    this.initialQueryParameters = const {},
  });

  final ShaderInfo shaderInfo;
  final Map<String, String> initialQueryParameters;

  @override
  State<ShaderScreen> createState() => _ShaderScreenState();
}

class _ShaderScreenState extends State<ShaderScreen> {
  late ShaderParamValues _paramValues;
  late final ValueNotifier<double> _timeNotifier;

  bool _playing = true;
  double _speed = 1.0;
  StageAspect _aspect = StageAspect.fill;
  bool _fullscreen = false;

  @override
  void initState() {
    super.initState();
    _timeNotifier = ValueNotifier<double>(0.0);
    _paramValues = decodeParamsFromQuery(
      widget.shaderInfo.builder.params,
      widget.initialQueryParameters,
    );
  }

  @override
  void didUpdateWidget(covariant ShaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shaderInfo.path != widget.shaderInfo.path) {
      _paramValues = decodeParamsFromQuery(
        widget.shaderInfo.builder.params,
        widget.initialQueryParameters,
      );
      _playing = true;
      _speed = 1.0;
      _aspect = StageAspect.fill;
      _fullscreen = false;
    }
  }

  @override
  void dispose() {
    _timeNotifier.dispose();
    super.dispose();
  }

  void _onParamChanged(String key, Object value) {
    setState(() {
      _paramValues = {..._paramValues, key: value};
    });
  }

  void _onPresetApplied(ShaderPreset preset) {
    setState(() {
      _paramValues = {
        ...defaultParamValues(widget.shaderInfo.builder.params),
        ...preset.values,
      };
    });
    _showToast('Applied "${preset.name}" preset');
  }

  void _resetParams() {
    setState(() {
      _paramValues = defaultParamValues(widget.shaderInfo.builder.params);
      _speed = 1.0;
    });
    _showToast('Reset uniforms to defaults');
  }

  Future<void> _copyPresetUrl() async {
    final query = encodeParamsToQuery(widget.shaderInfo.builder.params, _paramValues);
    const base = 'https://roszkowski.dev/shaders_gallery';
    final uri = Uri.parse('$base/shader/${widget.shaderInfo.path}').replace(
      queryParameters: query.isEmpty ? null : query,
    );
    await Clipboard.setData(ClipboardData(text: uri.toString()));
    _showToast('Copied shareable preset URL');
  }

  void _showToast(String message) {
    if (!mounted) return;
    final colors = StudioColors.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: colors.bg, fontWeight: FontWeight.w500)),
          backgroundColor: colors.text,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 2000),
          width: 320,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    final isModified = areParamValuesModified(widget.shaderInfo.builder.params, _paramValues) || _speed != 1.0;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_fullscreen) setState(() => _fullscreen = false);
        },
        const SingleActivator(LogicalKeyboardKey.space): () {
          setState(() => _playing = !_playing);
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: colors.bg,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    DetailsTopMenu(
                      shaderInfo: widget.shaderInfo,
                      isModified: isModified,
                      onReset: _resetParams,
                      onSharePresetUrl: _copyPresetUrl,
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 900;

                          final stage = _buildStage(colors, showAspectControls: isWide);
                          final inspector = StudioInspector(
                            shaderInfo: widget.shaderInfo,
                            paramValues: _paramValues,
                            speed: _speed,
                            onParamChanged: _onParamChanged,
                            onPresetApplied: _onPresetApplied,
                            onToast: _showToast,
                          );

                          if (isWide) {
                            return Row(
                              children: [
                                Expanded(child: stage),
                                Container(width: 1, color: colors.border),
                                SizedBox(width: 390, child: inspector),
                              ],
                            );
                          }

                          return Column(
                            children: [
                              SizedBox(
                                height: constraints.maxHeight * 0.44,
                                child: stage,
                              ),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: colors.surface,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                    border: Border(top: BorderSide(color: colors.border)),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: inspector,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
                if (_fullscreen) _buildFullscreenOverlay(colors),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStage(StudioColors colors, {required bool showAspectControls}) {
    final shaderView = ShaderAnimationView(
      shaderInfo: widget.shaderInfo,
      paramValues: _paramValues,
      playing: _playing,
      speed: _speed,
      timeNotifier: _timeNotifier,
      ignoreDefaultAspectRatio: _aspect != StageAspect.fill,
    );

    Widget framed = RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.border),
          color: widget.shaderInfo.backgroundColor ?? const Color(0xFF080B10),
        ),
        clipBehavior: Clip.antiAlias,
        child: shaderView,
      ),
    );

    if (_aspect.ratio != null) {
      framed = Center(
        child: AspectRatio(
          aspectRatio: _aspect.ratio!,
          child: framed,
        ),
      );
    }

    return Container(
      color: colors.stage,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _DotGridPainter(colors.border.withValues(alpha: 0.45))),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                showAspectControls ? 22 : 10,
                showAspectControls ? 20 : 10,
                showAspectControls ? 22 : 10,
                showAspectControls ? 72 : 56,
              ),
              child: framed,
            ),
          ),
          if (widget.shaderInfo.interactiveHint != null)
            Positioned(
              top: showAspectControls ? 32 : 18,
              left: showAspectControls ? 34 : 18,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xBF0B0D11),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x26FFFFFF)),
                  ),
                  child: Text(
                    widget.shaderInfo.interactiveHint!,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFFE2E8F0)),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: showAspectControls ? 16 : 8,
            left: 12,
            right: 12,
            child: Center(
              child: RepaintBoundary(
                child: StudioTransportBar(
                  playing: _playing,
                  speed: _speed,
                  aspect: _aspect,
                  timeNotifier: _timeNotifier,
                  showAspectControls: showAspectControls,
                  onTogglePlay: () => setState(() => _playing = !_playing),
                  onSpeedChanged: (s) => setState(() => _speed = s),
                  onAspectChanged: (a) => setState(() => _aspect = a),
                  onToggleFullscreen: () => setState(() => _fullscreen = true),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullscreenOverlay(StudioColors colors) {
    return Positioned.fill(
      child: Container(
        color: const Color(0xFF05070A),
        child: Stack(
          children: [
            Positioned.fill(
              child: ShaderAnimationView(
                shaderInfo: widget.shaderInfo,
                paramValues: _paramValues,
                playing: _playing,
                speed: _speed,
                ignoreDefaultAspectRatio: true,
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Material(
                color: colors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () => setState(() => _fullscreen = false),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fullscreen_exit_rounded, size: 16, color: colors.text),
                        const SizedBox(width: 6),
                        Text(
                          'Exit Fullscreen (Esc)',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.text),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter(this.color);
  final Color color;

  static Size? _cachedSize;
  static Float32List? _cachedPoints;

  static Float32List _pointsFor(Size size) {
    if (_cachedSize == size && _cachedPoints != null) {
      return _cachedPoints!;
    }
    const step = 20.0;
    final cols = ((size.width - step / 2) / step).floor() + 1;
    final rows = ((size.height - step / 2) / step).floor() + 1;
    if (cols <= 0 || rows <= 0) {
      return Float32List(0);
    }
    final pts = Float32List(cols * rows * 2);
    var idx = 0;
    for (var r = 0; r < rows; r++) {
      final y = step / 2 + r * step;
      for (var c = 0; c < cols; c++) {
        pts[idx++] = step / 2 + c * step;
        pts[idx++] = y;
      }
    }
    _cachedSize = size;
    _cachedPoints = pts;
    return pts;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pts = _pointsFor(size);
    if (pts.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawRawPoints(ui.PointMode.points, pts, paint);
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => old.color != color;
}
