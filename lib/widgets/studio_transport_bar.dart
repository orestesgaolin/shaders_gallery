import 'package:material_ui/material_ui.dart';

import '../theme/studio_theme.dart';

enum StageAspect {
  fill('Fill', null),
  square('1:1', 1.0),
  wide('16:9', 16 / 9),
  portrait('9:16', 9 / 16);

  const StageAspect(this.label, this.ratio);
  final String label;
  final double? ratio;
}

class StudioTransportBar extends StatelessWidget {
  const StudioTransportBar({
    super.key,
    required this.playing,
    required this.speed,
    required this.aspect,
    required this.timeNotifier,
    required this.showAspectControls,
    required this.onTogglePlay,
    required this.onSpeedChanged,
    required this.onAspectChanged,
    required this.onToggleFullscreen,
  });

  final bool playing;
  final double speed;
  final StageAspect aspect;
  final ValueNotifier<double> timeNotifier;
  final bool showAspectControls;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<StageAspect> onAspectChanged;
  final VoidCallback onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TransportIconButton(
              icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              tooltip: playing ? 'Pause (Space)' : 'Play (Space)',
              onPressed: onTogglePlay,
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 48,
              child: ValueListenableBuilder<double>(
                valueListenable: timeNotifier,
                builder: (context, time, _) {
                  return Text(
                    '${time.toStringAsFixed(1)}s',
                    textAlign: TextAlign.center,
                    style: studioMonoStyle(colors, fontSize: 11.5, color: colors.textMuted),
                  );
                },
              ),
            ),
            _Divider(colors: colors),
            _SegmentedPill<double>(
              options: const [
                (0.5, '0.5×'),
                (1.0, '1×'),
                (2.0, '2×'),
              ],
              selected: speed,
              onSelected: onSpeedChanged,
            ),
            if (showAspectControls) ...[
              _Divider(colors: colors),
              _SegmentedPill<StageAspect>(
                options: [
                  for (final a in StageAspect.values) (a, a.label),
                ],
                selected: aspect,
                onSelected: onAspectChanged,
              ),
            ],
            _Divider(colors: colors),
            _TransportIconButton(
              icon: Icons.fullscreen_rounded,
              tooltip: 'Fullscreen',
              onPressed: onToggleFullscreen,
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.colors});
  final StudioColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: colors.border,
    );
  }
}

class _TransportIconButton extends StatelessWidget {
  const _TransportIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.border),
            ),
            child: Icon(icon, size: 16, color: colors.text),
          ),
        ),
      ),
    );
  }
}

class _SegmentedPill<T> extends StatelessWidget {
  const _SegmentedPill({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in options)
            GestureDetector(
              onTap: () => onSelected(value),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: value == selected ? colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: value == selected ? FontWeight.w600 : FontWeight.w500,
                    color: value == selected ? colors.text : colors.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
