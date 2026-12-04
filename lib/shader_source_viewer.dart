import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ShaderSourceViewer extends StatefulWidget {
  final String assetKey;
  final String shaderName;

  const ShaderSourceViewer({
    super.key,
    required this.assetKey,
    required this.shaderName,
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
      // Convert shader path to asset path
      // e.g., 'shaders/crt_shader.frag' -> 'assets/shaders_text/crt_shader.frag'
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
      // Handle loading errors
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

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      backgroundColor: Colors.grey[100],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Text(
                      _error!,
                      style: TextStyle(color: Colors.red[400]),
                    ),
                  )
                : SelectableText(
                    _sourceCode!,
                    style: GoogleFonts.spaceMono(
                      fontSize: 14,
                      color: const Color.fromARGB(255, 33, 77, 34)
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
