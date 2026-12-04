import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'export/code_highlighter.dart';
import 'export/file_downloader.dart';
import 'theme/studio_theme.dart';

class ShaderSourceViewer extends StatefulWidget {
  final String assetKey;
  final String shaderName;
  final void Function(String message)? onToast;

  const ShaderSourceViewer({
    super.key,
    required this.assetKey,
    required this.shaderName,
    this.onToast,
  });

  @override
  State<ShaderSourceViewer> createState() => _ShaderSourceViewerState();
}

class _ShaderSourceViewerState extends State<ShaderSourceViewer> {
  String? _sourceCode;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadShaderSource();
  }

  @override
  void didUpdateWidget(covariant ShaderSourceViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetKey != widget.assetKey) {
      setState(() {
        _isLoading = true;
        _error = null;
        _sourceCode = null;
      });
      _loadShaderSource();
    }
  }

  Future<void> _loadShaderSource() async {
    final requestedAssetKey = widget.assetKey;
    try {
      String assetPath = requestedAssetKey;
      if (assetPath.startsWith('shaders/')) {
        final basename = assetPath.split('/').last;
        assetPath = 'assets/shaders_text/$basename';
      }

      final source = await rootBundle.loadString(assetPath);
      if (!mounted || widget.assetKey != requestedAssetKey) return;
      setState(() {
        _sourceCode = source;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || widget.assetKey != requestedAssetKey) return;
      String errorMessage;

      if (e is FormatException) {
        errorMessage = 'Shader file appears to be in binary format. Asset transformation may not be working correctly.';
      } else {
        errorMessage =
            'Failed to load shader source: $e\n\nEnsure shader files are copied to assets directory. Run: dart scripts/copy_shaders.dart';
      }

      setState(() {
        _error = errorMessage;
        _isLoading = false;
      });
    }
  }

  Future<void> _copySource() async {
    final src = _sourceCode;
    if (src == null) return;
    await Clipboard.setData(ClipboardData(text: src));
    widget.onToast?.call('Copied GLSL source to clipboard');
  }

  void _downloadSource() {
    final src = _sourceCode;
    if (src == null) return;
    final filename = widget.assetKey.split('/').last;
    final ok = downloadTextFile(filename, src);
    if (ok) {
      widget.onToast?.call('Downloaded $filename');
    } else {
      Clipboard.setData(ClipboardData(text: src));
      widget.onToast?.call('Copied $filename to clipboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    final lineCount = _sourceCode == null ? 0 : _sourceCode!.split('\n').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.assetKey,
                style: studioMonoStyle(colors, fontSize: 11.5, color: colors.textMuted),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _CodeActionButton(
              label: 'Copy GLSL',
              primary: true,
              onPressed: _sourceCode == null ? null : _copySource,
            ),
            const SizedBox(width: 6),
            _CodeActionButton(
              label: '.frag',
              onPressed: _sourceCode == null ? null : _downloadSource,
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
                      Text(
                        'GLSL ES · Flutter RuntimeEffect',
                        style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                      ),
                      Text(
                        '$lineCount lines',
                        style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? Center(child: CircularProgressIndicator(color: colors.accent))
                      : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: Text(
                              _error!,
                              style: TextStyle(color: Colors.red[400], fontSize: 12.5),
                            ),
                          ),
                        )
                      : Scrollbar(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(12),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SelectableText.rich(
                                highlightCodeSpan(_sourceCode!, colors, fontSize: 11.8),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CodeActionButton extends StatelessWidget {
  const _CodeActionButton({
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Material(
      color: primary ? colors.accent : colors.elevated,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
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
