import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../theme/studio_theme.dart';

class DetailsTopMenu extends StatelessWidget {
  const DetailsTopMenu({
    super.key,
    required this.shaderInfo,
    required this.isModified,
    required this.onReset,
    required this.onSharePresetUrl,
  });

  final ShaderInfo shaderInfo;
  final bool isModified;
  final VoidCallback onReset;
  final VoidCallback onSharePresetUrl;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 700;

        return Container(
          height: 56,
          padding: EdgeInsets.symmetric(horizontal: isCompact ? 10 : 18),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.border)),
          ),
          child: Row(
            children: [
              _StudioHeaderBtn(
                onTap: () => context.go('/'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 16, color: colors.text),
                    if (!isCompact) ...[
                      const SizedBox(width: 6),
                      Text('Gallery', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.text)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isCompact ? 155 : 240),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: colors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: shaderInfo.path,
                      isExpanded: true,
                      isDense: true,
                      dropdownColor: colors.surface,
                      icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: colors.textMuted),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.text),
                      items: [
                        for (final item in sortedShaders)
                          DropdownMenuItem<String>(
                            value: item.path,
                            child: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (nextPath) {
                        if (nextPath != null && nextPath != shaderInfo.path) {
                          context.go('/shader/$nextPath');
                        }
                      },
                    ),
                  ),
                ),
              ),
              if (isModified) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.modifiedSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Modified',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.modified),
                  ),
                ),
              ],
              const Spacer(),
              _StudioHeaderBtn(
                onTap: isModified ? onReset : null,
                child: Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isModified ? colors.text : colors.textMuted.withValues(alpha: 0.45),
                  ),
                ),
              ),
              if (!isCompact) ...[
                const SizedBox(width: 8),
                _StudioHeaderBtn(
                  onTap: onSharePresetUrl,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.link_rounded, size: 14, color: colors.textSecondary),
                      const SizedBox(width: 6),
                      Text('Copy Preset URL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: colors.text)),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 8),
              _StudioHeaderBtn(
                width: 34,
                padding: EdgeInsets.zero,
                onTap: toggleStudioTheme,
                child: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  size: 16,
                  color: colors.text,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StudioHeaderBtn extends StatelessWidget {
  const _StudioHeaderBtn({
    required this.child,
    required this.onTap,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 10),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double? width;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Material(
      color: colors.elevated,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          width: width,
          height: 34,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: colors.border),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}
