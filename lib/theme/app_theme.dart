import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Global light/dark theme controller shared across the entire app.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.dark;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void toggle() {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}

/// Inherited accessor so any widget can read or toggle the app theme.
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope not found in widget tree.');
    return scope!.notifier!;
  }
}

/// Semantic color tokens matching the Lyric Player theme in both modes.
@immutable
class LyriclyPalette extends ThemeExtension<LyriclyPalette> {
  const LyriclyPalette({
    required this.background,
    required this.glow,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.accent,
    required this.accentSoft,
    required this.activePillBg,
    required this.activePillFg,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.arabicText,
    required this.romanText,
    required this.englishText,
    required this.navBg,
  });

  final Color background;
  final Color glow;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color accent;
  final Color accentSoft;
  final Color activePillBg;
  final Color activePillFg;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color arabicText;
  final Color romanText;
  final Color englishText;
  final Color navBg;

  static const light = LyriclyPalette(
    background: Color(0xFFF5F6FB),
    glow: Color(0x106366F1), // subtle 6% indigo glow for consistent light-mode surfaces
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFE2E6F3),
    accent: Color(0xFF4F46E5),
    accentSoft: Color(0x1A4F46E5),
    activePillBg: Color(0xFF111827),
    activePillFg: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    arabicText: Color(0xFF78716C),
    romanText: Color(0xFF3B446E),
    englishText: Color(0xFF0F172A),
    navBg: Color(0xF5FFFFFF),
  );

  static const dark = LyriclyPalette(
    background: Color(0xFF07080D),
    glow: Color(0x1A6366F1), // subtle 10% indigo glow keeping headers crisp
    surface: Color(0xFF10121C),
    surfaceElevated: Color(0xFF161927),
    border: Color(0x1FFFFFFF),
    accent: Color(0xFF818CF8),
    accentSoft: Color(0x26818CF8),
    activePillBg: Color(0xFFFFFFFF),
    activePillFg: Color(0xFF090A0F),
    textPrimary: Color(0xF2FFFFFF),
    textSecondary: Color(0xB8DAE4FF),
    textMuted: Color(0x88A5B4FC),
    arabicText: Color(0xB3FFF5E1),
    romanText: Color(0xCCDAE4FF),
    englishText: Color(0xF5FFFFFF),
    navBg: Color(0xEB0B0D15),
  );

  @override
  LyriclyPalette copyWith({
    Color? background,
    Color? glow,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? accent,
    Color? accentSoft,
    Color? activePillBg,
    Color? activePillFg,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? arabicText,
    Color? romanText,
    Color? englishText,
    Color? navBg,
  }) {
    return LyriclyPalette(
      background: background ?? this.background,
      glow: glow ?? this.glow,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      activePillBg: activePillBg ?? this.activePillBg,
      activePillFg: activePillFg ?? this.activePillFg,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      arabicText: arabicText ?? this.arabicText,
      romanText: romanText ?? this.romanText,
      englishText: englishText ?? this.englishText,
      navBg: navBg ?? this.navBg,
    );
  }

  @override
  LyriclyPalette lerp(ThemeExtension<LyriclyPalette>? other, double t) {
    if (other is! LyriclyPalette) return this;
    return LyriclyPalette(
      background: Color.lerp(background, other.background, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      activePillBg: Color.lerp(activePillBg, other.activePillBg, t)!,
      activePillFg: Color.lerp(activePillFg, other.activePillFg, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      arabicText: Color.lerp(arabicText, other.arabicText, t)!,
      romanText: Color.lerp(romanText, other.romanText, t)!,
      englishText: Color.lerp(englishText, other.englishText, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
    );
  }
}

extension LyriclyThemeX on BuildContext {
  LyriclyPalette get palette =>
      Theme.of(this).extension<LyriclyPalette>() ?? LyriclyPalette.dark;
}

ThemeData buildLyriclyTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? LyriclyPalette.dark : LyriclyPalette.light;
  final baseFontFamily = GoogleFonts.plusJakartaSans().fontFamily;
  final baseText =
      (isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme).apply(
    bodyColor: palette.textPrimary,
    displayColor: palette.textPrimary,
    fontFamily: baseFontFamily,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: baseFontFamily,
    scaffoldBackgroundColor: palette.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      primary: palette.accent,
      surface: palette.surface,
    ),
    textTheme: baseText,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: palette.textPrimary,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
        letterSpacing: -0.3,
      ),
    ),
    dividerColor: palette.border,
    extensions: [palette],
  );
}

/// Renders the signature Lyric Player background with a subtle radial indigo glow.
class AmbientBackdrop extends StatelessWidget {
  const AmbientBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.background,
        gradient: RadialGradient(
          center: const Alignment(0, -0.85),
          radius: 1.35,
          colors: [
            p.glow,
            p.background,
          ],
          stops: const [0.0, 0.72],
        ),
      ),
      child: child,
    );
  }
}
