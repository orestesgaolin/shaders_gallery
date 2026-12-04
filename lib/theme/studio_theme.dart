import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Global theme mode notifier — defaults to Optical Bench Dark Studio.
final ValueNotifier<ThemeMode> studioThemeMode = ValueNotifier<ThemeMode>(ThemeMode.dark);

void toggleStudioTheme() {
  studioThemeMode.value = studioThemeMode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
}

/// Calibrated "Optical Bench" color palette for both Dark and Light studio themes.
@immutable
class StudioColors extends ThemeExtension<StudioColors> {
  const StudioColors({
    required this.bg,
    required this.surface,
    required this.elevated,
    required this.elevatedHover,
    required this.stage,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.accentFg,
    required this.modified,
    required this.modifiedSoft,
    required this.success,
    required this.codeBg,
    required this.codeKw,
    required this.codeType,
    required this.codeStr,
    required this.codeNum,
    required this.codeCmt,
  });

  final Color bg;
  final Color surface;
  final Color elevated;
  final Color elevatedHover;
  final Color stage;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color accentFg;
  final Color modified;
  final Color modifiedSoft;
  final Color success;
  final Color codeBg;
  final Color codeKw;
  final Color codeType;
  final Color codeStr;
  final Color codeNum;
  final Color codeCmt;

  static const dark = StudioColors(
    bg: Color(0xFF0B0D11),
    surface: Color(0xFF12151B),
    elevated: Color(0xFF181C24),
    elevatedHover: Color(0xFF212733),
    stage: Color(0xFF07090D),
    border: Color(0xFF232936),
    borderStrong: Color(0xFF353E50),
    text: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF8B95A7),
    accent: Color(0xFF38BDF8),
    accentSoft: Color(0x2438BDF8),
    accentFg: Color(0xFF07131D),
    modified: Color(0xFFF59E0B),
    modifiedSoft: Color(0x29F59E0B),
    success: Color(0xFF10B981),
    codeBg: Color(0xFF0D1016),
    codeKw: Color(0xFFC084FC),
    codeType: Color(0xFF38BDF8),
    codeStr: Color(0xFF34D399),
    codeNum: Color(0xFFFBBF24),
    codeCmt: Color(0xFF64748B),
  );

  static const light = StudioColors(
    bg: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFEDF0F5),
    elevatedHover: Color(0xFFE3E8F0),
    stage: Color(0xFFE6E9EF),
    border: Color(0xFFDCE1EA),
    borderStrong: Color(0xFFC4CDDB),
    text: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF0284C7),
    accentSoft: Color(0x1F0284C7),
    accentFg: Color(0xFFFFFFFF),
    modified: Color(0xFFD97706),
    modifiedSoft: Color(0x24D97706),
    success: Color(0xFF059669),
    codeBg: Color(0xFFF1F4F9),
    codeKw: Color(0xFF7C3AED),
    codeType: Color(0xFF0369A1),
    codeStr: Color(0xFF047857),
    codeNum: Color(0xFFB45309),
    codeCmt: Color(0xFF64748B),
  );

  static StudioColors of(BuildContext context) {
    final ext = Theme.of(context).extension<StudioColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  StudioColors copyWith({
    Color? bg,
    Color? surface,
    Color? elevated,
    Color? elevatedHover,
    Color? stage,
    Color? border,
    Color? borderStrong,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? accentFg,
    Color? modified,
    Color? modifiedSoft,
    Color? success,
    Color? codeBg,
    Color? codeKw,
    Color? codeType,
    Color? codeStr,
    Color? codeNum,
    Color? codeCmt,
  }) {
    return StudioColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      elevatedHover: elevatedHover ?? this.elevatedHover,
      stage: stage ?? this.stage,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentFg: accentFg ?? this.accentFg,
      modified: modified ?? this.modified,
      modifiedSoft: modifiedSoft ?? this.modifiedSoft,
      success: success ?? this.success,
      codeBg: codeBg ?? this.codeBg,
      codeKw: codeKw ?? this.codeKw,
      codeType: codeType ?? this.codeType,
      codeStr: codeStr ?? this.codeStr,
      codeNum: codeNum ?? this.codeNum,
      codeCmt: codeCmt ?? this.codeCmt,
    );
  }

  @override
  StudioColors lerp(ThemeExtension<StudioColors>? other, double t) {
    if (other is! StudioColors) return this;
    return StudioColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      elevatedHover: Color.lerp(elevatedHover, other.elevatedHover, t)!,
      stage: Color.lerp(stage, other.stage, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentFg: Color.lerp(accentFg, other.accentFg, t)!,
      modified: Color.lerp(modified, other.modified, t)!,
      modifiedSoft: Color.lerp(modifiedSoft, other.modifiedSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      codeBg: Color.lerp(codeBg, other.codeBg, t)!,
      codeKw: Color.lerp(codeKw, other.codeKw, t)!,
      codeType: Color.lerp(codeType, other.codeType, t)!,
      codeStr: Color.lerp(codeStr, other.codeStr, t)!,
      codeNum: Color.lerp(codeNum, other.codeNum, t)!,
      codeCmt: Color.lerp(codeCmt, other.codeCmt, t)!,
    );
  }
}

ShadThemeData buildShadTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return ShadThemeData(
    colorScheme: isDark ? const ShadSlateColorScheme.dark() : const ShadSlateColorScheme.light(),
    brightness: brightness,
    textTheme: ShadTextTheme.fromGoogleFont(GoogleFonts.inter),
  );
}

ThemeData buildStudioMaterialTheme(ThemeData base, Brightness brightness, {PageTransitionsTheme? pageTransitionsTheme}) {
  final colors = brightness == Brightness.dark ? StudioColors.dark : StudioColors.light;
  return base.copyWith(
    brightness: brightness,
    scaffoldBackgroundColor: colors.bg,
    colorScheme: base.colorScheme.copyWith(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.accentFg,
      surface: colors.surface,
      onSurface: colors.text,
      outline: colors.border,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colors.accent,
      inactiveTrackColor: colors.border,
      thumbColor: colors.accent,
      overlayColor: colors.accentSoft,
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
    ),
    pageTransitionsTheme: pageTransitionsTheme ?? base.pageTransitionsTheme,
    extensions: [colors],
  );
}

TextStyle studioMonoStyle(StudioColors colors, {double fontSize = 12, Color? color, FontWeight? fontWeight}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    color: color ?? colors.text,
    fontWeight: fontWeight,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
