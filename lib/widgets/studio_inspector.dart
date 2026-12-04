import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../export/code_highlighter.dart';
import '../export/dart_exporter.dart';
import '../export/file_downloader.dart';
import '../main.dart';
import '../shader_params.dart';
import '../shader_source_viewer.dart';
import '../theme/studio_theme.dart';

enum InspectorTab { customize, dartExport, glsl }

class StudioInspector extends StatefulWidget {
  const StudioInspector({
    super.key,
    required this.shaderInfo,
    required this.paramValues,
    required this.speed,
    required this.onParamChanged,
    required this.onPresetApplied,
    required this.onToast,
  });

  final ShaderInfo shaderInfo;
  final ShaderParamValues paramValues;
  final double speed;
  final void Function(String key, Object value) onParamChanged;
  final void Function(ShaderPreset preset) onPresetApplied;
  final void Function(String message) onToast;

  @override
  State<StudioInspector> createState() => _StudioInspectorState();
}

class _StudioInspectorState extends State<StudioInspector> {
  InspectorTab _tab = InspectorTab.customize;
  bool _showPubspec = false;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);

    return Container(
      color: colors.surface,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: Row(
              children: [
                _TabButton(
                  label: 'Customize',
                  selected: _tab == InspectorTab.customize,
                  onTap: () => setState(() => _tab = InspectorTab.customize),
                ),
                const SizedBox(width: 4),
                _TabButton(
                  label: 'Dart Export',
                  selected: _tab == InspectorTab.dartExport,
                  onTap: () => setState(() => _tab = InspectorTab.dartExport),
                ),
                const SizedBox(width: 4),
                _TabButton(
                  label: 'GLSL',
                  selected: _tab == InspectorTab.glsl,
                  onTap: () => setState(() => _tab = InspectorTab.glsl),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (_tab) {
              InspectorTab.customize => _CustomizeTab(
                shaderInfo: widget.shaderInfo,
                paramValues: widget.paramValues,
                onParamChanged: widget.onParamChanged,
                onPresetApplied: widget.onPresetApplied,
              ),
              InspectorTab.dartExport => _DartExportTab(
                shaderInfo: widget.shaderInfo,
                paramValues: widget.paramValues,
                speed: widget.speed,
                showPubspec: _showPubspec,
                onToggleMode: (pubspec) => setState(() => _showPubspec = pubspec),
                onToast: widget.onToast,
              ),
              InspectorTab.glsl => Padding(
                padding: const EdgeInsets.all(14),
                child: ShaderSourceViewer(
                  assetKey: widget.shaderInfo.assetKey,
                  shaderName: widget.shaderInfo.name,
                  onToast: widget.onToast,
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Expanded(
      child: Material(
        color: selected ? colors.accentSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected ? colors.accent.withValues(alpha: 0.4) : Colors.transparent,
              ),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? colors.accent : colors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomizeTab extends StatelessWidget {
  const _CustomizeTab({
    required this.shaderInfo,
    required this.paramValues,
    required this.onParamChanged,
    required this.onPresetApplied,
  });

  final ShaderInfo shaderInfo;
  final ShaderParamValues paramValues;
  final void Function(String key, Object value) onParamChanged;
  final void Function(ShaderPreset preset) onPresetApplied;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    final params = shaderInfo.builder.params;
    final presets = shaderInfo.builder.presets;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (presets.isNotEmpty) ...[
          Text(
            'PRESETS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in presets)
                _PresetChip(
                  label: preset.name,
                  selected: matchesPreset(preset, paramValues),
                  onTap: () => onPresetApplied(preset),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'SHADER UNIFORMS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: colors.textMuted,
              ),
            ),
            Text(
              '${params.length} tunable',
              style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (params.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.elevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              'This shader uses universal stage controls (Play/Pause, speed, aspect ratio, fullscreen). Switch to Dart Export to copy a standalone widget.',
              style: TextStyle(fontSize: 12.5, color: colors.textSecondary, height: 1.45),
            ),
          )
        else
          for (final param in params) ...[
            _ParamControl(
              param: param,
              value: paramValues[param.key] ?? param.defaultValue,
              onChanged: (val) => onParamChanged(param.key, val),
            ),
            const SizedBox(height: 14),
          ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (shaderInfo.description.isNotEmpty) ...[
                Text(
                  shaderInfo.description,
                  style: TextStyle(fontSize: 12.5, color: colors.textSecondary, height: 1.45),
                ),
                const SizedBox(height: 10),
              ],
              Divider(height: 1, color: colors.border),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Author: ${shaderInfo.author}',
                      style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    shaderInfo.dateAdded.toString().split(' ')[0],
                    style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _LinkButton(
                      icon: Icons.code_rounded,
                      label: 'Flutter Code',
                      url: shaderInfo.githubSourceUrl,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _LinkButton(
                      icon: Icons.open_in_new_rounded,
                      label: 'Original Source',
                      url: shaderInfo.sourceUrl,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Material(
      color: selected ? colors.accentSoft : colors.elevated,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? colors.accent : colors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? colors.accent : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ParamControl extends StatelessWidget {
  const _ParamControl({
    required this.param,
    required this.value,
    required this.onChanged,
  });

  final ShaderParam param;
  final Object value;
  final ValueChanged<Object> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);

    return switch (param) {
      FloatParam p => _buildFloatControl(context, colors, p, (value as num).toDouble()),
      EnumParam p => _buildEnumControl(context, colors, p, value as int),
      ColorParam p => _buildColorControl(context, colors, p, value as Color),
      BoolParam p => _buildBoolControl(context, colors, p, value as bool),
    };
  }

  Widget _buildFloatControl(BuildContext context, StudioColors colors, FloatParam p, double current) {
    final formatted = p.step >= 1.0 ? '${current.round()}' : current.toStringAsFixed(2);
    final divisions = ((p.max - p.min) / p.step).round().clamp(1, 200);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      p.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.text),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(child: _UniformTag(name: p.uniformName)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$formatted${p.unit ?? ''}',
              style: studioMonoStyle(colors, fontSize: 12, color: colors.textSecondary),
            ),
          ],
        ),
        Slider(
          value: current.clamp(p.min, p.max),
          min: p.min,
          max: p.max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildEnumControl(BuildContext context, StudioColors colors, EnumParam p, int current) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                p.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.text),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: _UniformTag(name: p.uniformName)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              for (var i = 0; i < p.options.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: current == i ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        p.options[i],
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: current == i ? FontWeight.w600 : FontWeight.w500,
                          color: current == i ? colors.text : colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildColorControl(BuildContext context, StudioColors colors, ColorParam p, Color current) {
    return InkWell(
      onTap: () => _openColorPickerDialog(context, p.label, current, onChanged),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: colors.elevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      p.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.text),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(child: _UniformTag(name: p.uniformName)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              colorToHex(current),
              style: studioMonoStyle(colors, fontSize: 11.5, color: colors.textSecondary),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: current,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: colors.borderStrong),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoolControl(BuildContext context, StudioColors colors, BoolParam p, bool current) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    p.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.text),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(child: _UniformTag(name: p.uniformName)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: current,
            activeTrackColor: colors.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _UniformTag extends StatelessWidget {
  const _UniformTag({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: studioMonoStyle(colors, fontSize: 10, color: colors.textMuted),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.icon,
    required this.label,
    required this.url,
  });

  final IconData icon;
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: () => launchUrl(Uri.parse(url)),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: colors.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: colors.textSecondary),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: colors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DartExportTab extends StatelessWidget {
  const _DartExportTab({
    required this.shaderInfo,
    required this.paramValues,
    required this.speed,
    required this.showPubspec,
    required this.onToggleMode,
    required this.onToast,
  });

  final ShaderInfo shaderInfo;
  final ShaderParamValues paramValues;
  final double speed;
  final bool showPubspec;
  final ValueChanged<bool> onToggleMode;
  final void Function(String message) onToast;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    final code = showPubspec
        ? generatePubspecSnippet(shaderInfo)
        : generateDartWidgetCode(shaderInfo, paramValues, speed: speed);
    final filename = showPubspec ? 'pubspec.yaml' : dartExportFileName(shaderInfo);
    final uniformCount = shaderInfo.builder.params.fold<int>(3, (acc, p) => acc + p.floatSlotCount);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MiniSeg(
                      label: 'Widget',
                      selected: !showPubspec,
                      onTap: () => onToggleMode(false),
                    ),
                    _MiniSeg(
                      label: 'pubspec.yaml',
                      selected: showPubspec,
                      onTap: () => onToggleMode(true),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ExportBtn(
                    label: 'Copy Dart',
                    primary: true,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: code));
                      onToast('Copied $filename to clipboard');
                    },
                  ),
                  const SizedBox(width: 6),
                  _ExportBtn(
                    label: '.dart',
                    onTap: () {
                      final dartCode = generateDartWidgetCode(shaderInfo, paramValues, speed: speed);
                      final dartName = dartExportFileName(shaderInfo);
                      final ok = downloadTextFile(dartName, dartCode);
                      if (ok) {
                        onToast('Downloaded $dartName');
                      } else {
                        Clipboard.setData(ClipboardData(text: dartCode));
                        onToast('Copied $dartName to clipboard');
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colors.codeBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      border: Border(bottom: BorderSide(color: colors.border)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            filename,
                            style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '$uniformCount floats baked',
                          style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Scrollbar(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SelectableText.rich(
                            highlightCodeSpan(code, colors, fontSize: 11.8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.elevated,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              'Current slider, enum, and color values are baked directly into setFloat bindings in GLSL uniform order.',
              style: TextStyle(fontSize: 11.5, color: colors.textSecondary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSeg extends StatelessWidget {
  const _MiniSeg({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? colors.text : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _ExportBtn extends StatelessWidget {
  const _ExportBtn({required this.label, required this.onTap, this.primary = false});
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Material(
      color: primary ? colors.accent : colors.elevated,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: primary ? Colors.transparent : colors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primary ? colors.accentFg : colors.text,
            ),
          ),
        ),
      ),
    );
  }
}

const _studioSwatches = <Color>[
  Color(0xFF94FFAF),
  Color(0xFF38BDF8),
  Color(0xFFFBBF24),
  Color(0xFFF97316),
  Color(0xFFEC4899),
  Color(0xFF818CF8),
  Color(0xFFFFFFFF),
  Color(0xFFF4F1EA),
  Color(0xFF9FADBC),
  Color(0xFF18181B),
  Color(0xFF000C38),
  Color(0xFF1A0F05),
];

void _openColorPickerDialog(
  BuildContext context,
  String title,
  Color initial,
  ValueChanged<Color> onSelected,
) {
  showDialog<void>(
    context: context,
    builder: (ctx) {
      var r = (initial.r * 255).round();
      var g = (initial.g * 255).round();
      var b = (initial.b * 255).round();

      return StatefulBuilder(
        builder: (context, setState) {
          final colors = StudioColors.of(context);
          final color = Color.fromARGB(255, r, g, b);

          void apply(Color next) {
            setState(() {
              r = (next.r * 255).round();
              g = (next.g * 255).round();
              b = (next.b * 255).round();
            });
            onSelected(next);
          }

          return AlertDialog(
            backgroundColor: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colors.border),
            ),
            title: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colors.borderStrong),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: TextStyle(fontSize: 16, color: colors.text)),
                ),
                Text(colorToHex(color), style: studioMonoStyle(colors, fontSize: 12, color: colors.textMuted)),
              ],
            ),
            content: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final swatch in _studioSwatches)
                        GestureDetector(
                          onTap: () => apply(swatch),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: swatch,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: swatch == color ? colors.accent : colors.borderStrong,
                                width: swatch == color ? 2 : 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ChannelSlider(
                    label: 'R',
                    value: r,
                    activeColor: Colors.redAccent,
                    onChanged: (v) {
                      setState(() => r = v);
                      onSelected(Color.fromARGB(255, r, g, b));
                    },
                  ),
                  _ChannelSlider(
                    label: 'G',
                    value: g,
                    activeColor: Colors.greenAccent,
                    onChanged: (v) {
                      setState(() => g = v);
                      onSelected(Color.fromARGB(255, r, g, b));
                    },
                  ),
                  _ChannelSlider(
                    label: 'B',
                    value: b,
                    activeColor: Colors.lightBlueAccent,
                    onChanged: (v) {
                      setState(() => b = v);
                      onSelected(Color.fromARGB(255, r, g, b));
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text('Done', style: TextStyle(color: colors.accent)),
              ),
            ],
          );
        },
      );
    },
  );
}

class _ChannelSlider extends StatelessWidget {
  const _ChannelSlider({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  final String label;
  final int value;
  final Color activeColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text(label, style: studioMonoStyle(colors, fontSize: 12, color: colors.textMuted)),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 255,
            activeColor: activeColor,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: studioMonoStyle(colors, fontSize: 11.5, color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}
