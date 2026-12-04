import 'package:material_ui/material_ui.dart';
import 'package:shaders/main.dart';

import '../theme/studio_theme.dart';

class ShaderCard extends StatefulWidget {
  const ShaderCard({super.key, required this.shaderInfo, required this.onTap});

  final ShaderInfo shaderInfo;
  final VoidCallback onTap;

  @override
  State<ShaderCard> createState() => _ShaderCardState();
}

class _ShaderCardState extends State<ShaderCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    final info = widget.shaderInfo;
    final paramCount = info.builder.params.length;
    final isCustomizable = paramCount > 0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _hovered ? colors.borderStrong : colors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.24 : 0.1),
                blurRadius: _hovered ? 22 : 8,
                offset: Offset(0, _hovered ? 8 : 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _hovered ? 1.03 : 1.0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: Image.asset(
                        'assets/screenshots/${info.path}.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      right: 10,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _PreviewBadge(label: info.category.label),
                          _PreviewBadge(
                            label: isCustomizable ? '$paramCount params' : 'Universal',
                            accent: isCustomizable,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              info.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                                color: colors.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            info.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        info.description.isEmpty ? 'Procedural GLSL fragment shader for Flutter.' : info.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, height: 1.4, color: colors.textSecondary),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            info.dateAdded.toString().split(' ')[0],
                            style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                          ),
                          Text(
                            isCustomizable ? 'Customize & Export →' : 'Inspect & Export →',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: colors.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewBadge extends StatelessWidget {
  const _PreviewBadge({required this.label, this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent ? const Color(0xDB0284C7) : const Color(0xBF0B0D11),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accent ? const Color(0x8038BDF8) : const Color(0x26FFFFFF),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFFF1F5F9),
        ),
      ),
    );
  }
}
