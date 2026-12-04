import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/studio_theme.dart';

class TopMenu extends StatelessWidget {
  const TopMenu({
    super.key,
    this.searchController,
    this.onSearchChanged,
    this.onOpenStudio,
  });

  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onOpenStudio;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 700;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final versionText = isRunningWithWasm
            ? '${FlutterVersion.version ?? ''} · WASM'.trim()
            : (FlutterVersion.version ?? '');

        return Container(
          height: 58,
          padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 20),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.border)),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => context.go('/'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _BrandMark(),
                      const SizedBox(width: 10),
                      Text(
                        'Shaders Gallery',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: colors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isCompact && versionText.isNotEmpty) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Flutter $versionText',
                        style: studioMonoStyle(colors, fontSize: 11, color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              if (onSearchChanged != null) ...[
                SizedBox(
                  width: isCompact ? 132 : 220,
                  height: 34,
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    style: TextStyle(fontSize: 13, color: colors.text),
                    decoration: InputDecoration(
                      hintText: isCompact ? 'Search' : 'Search shaders...',
                      hintStyle: TextStyle(fontSize: 12.5, color: colors.textMuted),
                      prefixIcon: Icon(Icons.search_rounded, size: 16, color: colors.textMuted),
                      prefixIconConstraints: const BoxConstraints(minWidth: 32),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      filled: true,
                      fillColor: colors.elevated,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(7),
                        borderSide: BorderSide(color: colors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(7),
                        borderSide: BorderSide(color: colors.accent),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              _ThemeToggleButton(isDark: isDark),
              const SizedBox(width: 8),
              ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: () {
                  launchUrl(Uri.parse('https://github.com/orestesgaolin/shaders_gallery'));
                },
                child: isCompact
                    ? Icon(Icons.code_rounded, size: 16, color: colors.text)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.code_rounded, size: 15, color: colors.text),
                          const SizedBox(width: 6),
                          Text('GitHub', style: TextStyle(fontSize: 12.5, color: colors.text)),
                        ],
                      ),
              ),
              if (!isCompact && onOpenStudio != null) ...[
                const SizedBox(width: 8),
                Material(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(7),
                  child: InkWell(
                    onTap: onOpenStudio,
                    borderRadius: BorderRadius.circular(7),
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      child: Text(
                        'Open Studio',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colors.accentFg,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const SweepGradient(
          colors: [
            Color(0xFF38BDF8),
            Color(0xFF818CF8),
            Color(0xFFF472B6),
            Color(0xFF38BDF8),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Tooltip(
      message: isDark ? 'Switch to Light Studio' : 'Switch to Dark Studio',
      child: Material(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: toggleStudioTheme,
          borderRadius: BorderRadius.circular(7),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: colors.border),
            ),
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 16,
              color: colors.text,
            ),
          ),
        ),
      ),
    );
  }
}

const isRunningWithWasm = bool.fromEnvironment('dart.tool.dart2wasm');
