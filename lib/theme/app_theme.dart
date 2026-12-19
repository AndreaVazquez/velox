import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppFonts {
  static const sans = 'Inter';
}

const kTabular = [FontFeature.tabularFigures()];

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.success,
    required this.successSoft,
    required this.error,
    required this.errorSoft,
    required this.gold,
    required this.hues,
    required this.hueSoft,
    required this.heat,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textFaint;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color success;
  final Color successSoft;
  final Color error;
  final Color errorSoft;
  final Color gold;

  /// One colour per module, with a soft tint for backgrounds.
  final List<Color> hues;
  final List<Color> hueSoft;

  /// Sequential ramp (one hue, validated light→dark) for activity cells.
  final List<Color> heat;

  Color hue(int i) => hues[i % hues.length];
  Color hueBg(int i) => hueSoft[i % hueSoft.length];

  static const light = AppPalette(
    bg: Color(0xFFF6F4EF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEFECE5),
    border: Color(0xFFE6E2D9),
    text: Color(0xFF1B1A1F),
    textMuted: Color(0xFF66646D),
    textFaint: Color(0xFF9D9AA3),
    accent: Color(0xFF3D4ED8),
    accentSoft: Color(0xFFE8EAFC),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF1E8A57),
    successSoft: Color(0xFFE1F2E8),
    error: Color(0xFFD1452E),
    errorSoft: Color(0xFFFBE7E2),
    gold: Color(0xFFE0A21F),
    hues: [
      Color(0xFF4A8A62),
      Color(0xFF3D4ED8),
      Color(0xFFC07A1F),
      Color(0xFFC0466A),
      Color(0xFF1F8C96),
      Color(0xFF8A4FA6),
    ],
    hueSoft: [
      Color(0xFFE5F0E8),
      Color(0xFFE8EAFC),
      Color(0xFFF7ECDC),
      Color(0xFFF7E4EA),
      Color(0xFFDDF0F1),
      Color(0xFFF2E7F6),
    ],
    heat: [Color(0xFFA8AFED), Color(0xFF7380E3), Color(0xFF3D4ED8), Color(0xFF2C389C)],
  );

  static const dark = AppPalette(
    bg: Color(0xFF101013),
    surface: Color(0xFF18181C),
    surfaceAlt: Color(0xFF232328),
    border: Color(0xFF2B2B31),
    text: Color(0xFFF1EFEA),
    textMuted: Color(0xFFA19FA9),
    textFaint: Color(0xFF6A6872),
    accent: Color(0xFF8F9BFF),
    accentSoft: Color(0xFF24284D),
    onAccent: Color(0xFF0E1030),
    success: Color(0xFF55C48B),
    successSoft: Color(0xFF15302A),
    error: Color(0xFFFF7E6A),
    errorSoft: Color(0xFF3A201C),
    gold: Color(0xFFF2C14E),
    hues: [
      Color(0xFF7DC297),
      Color(0xFF8F9BFF),
      Color(0xFFE9AA5B),
      Color(0xFFEC809D),
      Color(0xFF5DC6CF),
      Color(0xFFC895DE),
    ],
    hueSoft: [
      Color(0xFF1A2B21),
      Color(0xFF24284D),
      Color(0xFF33281A),
      Color(0xFF37202A),
      Color(0xFF15302F),
      Color(0xFF2E2036),
    ],
    heat: [Color(0xFF4A4F7B), Color(0xFF5F67A4), Color(0xFF7781D2), Color(0xFF8F9BFF)],
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      border: l(border, other.border),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      textFaint: l(textFaint, other.textFaint),
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccent: l(onAccent, other.onAccent),
      success: l(success, other.success),
      successSoft: l(successSoft, other.successSoft),
      error: l(error, other.error),
      errorSoft: l(errorSoft, other.errorSoft),
      gold: l(gold, other.gold),
      hues: [for (var i = 0; i < hues.length; i++) l(hues[i], other.hues[i])],
      hueSoft: [for (var i = 0; i < hueSoft.length; i++) l(hueSoft[i], other.hueSoft[i])],
      heat: [for (var i = 0; i < heat.length; i++) l(heat[i], other.heat[i])],
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

/// Text styles used across the app.
class Txt {
  /// Page titles: one family throughout, set tight and bold.
  static TextStyle display(BuildContext c, [double size = 32]) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.12,
        letterSpacing: -size * 0.032,
        fontWeight: FontWeight.w700,
        color: c.palette.text,
      );

  /// Section headings inside a page.
  static TextStyle section(BuildContext c, [double size = 19]) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.25,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w700,
        color: c.palette.text,
      );

  static TextStyle title(BuildContext c, [double size = 17]) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.3,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w600,
        color: c.palette.text,
      );

  static TextStyle body(BuildContext c, [double size = 15.5]) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.55,
        letterSpacing: -0.1,
        color: c.palette.text,
      );

  static TextStyle muted(BuildContext c, [double size = 14.5]) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.5,
        letterSpacing: -0.05,
        color: c.palette.textMuted,
      );

  static TextStyle label(BuildContext c, [double size = 13]) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.3,
        fontWeight: FontWeight.w500,
        color: c.palette.textMuted,
      );

  /// Small contextual label above or beside content, in sentence case.
  static TextStyle eyebrow(BuildContext c, {Color? color}) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: 13.5,
        height: 1.3,
        letterSpacing: -0.05,
        fontWeight: FontWeight.w500,
        color: color ?? c.palette.textMuted,
      );

  /// Standalone figures (stat tiles, hero numbers) keep proportional digits.
  static TextStyle figure(BuildContext c, double size, {Color? color}) => TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.05,
        letterSpacing: size > 40 ? -1.5 : -0.5,
        fontWeight: FontWeight.w600,
        color: color ?? c.palette.text,
      );

  static TextStyle number(
    BuildContext c,
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double letterSpacing = -0.6,
  }) =>
      TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: size,
        height: 1.15,
        letterSpacing: letterSpacing,
        fontWeight: weight,
        fontFeatures: kTabular,
        color: color ?? c.palette.text,
      );
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.light ? AppPalette.light : AppPalette.dark;
  final scheme = ColorScheme.fromSeed(seedColor: p.accent, brightness: brightness).copyWith(
    primary: p.accent,
    onPrimary: p.onAccent,
    secondary: p.accent,
    surface: p.surface,
    onSurface: p.text,
    onSurfaceVariant: p.textMuted,
    surfaceContainerHighest: p.surfaceAlt,
    outline: p.border,
    outlineVariant: p.border,
    error: p.error,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: AppFonts.sans,
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    splashFactory: InkRipple.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [p],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: AppFonts.sans,
      bodyColor: p.text,
      displayColor: p.text,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: p.text,
      systemOverlayStyle: brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.accentSoft,
      elevation: 0,
      height: 70,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 23,
          color: s.contains(WidgetState.selected) ? p.accent : p.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: AppFonts.sans,
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? p.text : p.textMuted,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: p.text,
        height: 1.2,
      ),
      contentTextStyle: TextStyle(
        fontFamily: AppFonts.sans,
        fontSize: 15,
        height: 1.5,
        color: p.textMuted,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onAccent : p.textFaint,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.accent : p.surfaceAlt,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.text,
      contentTextStyle: TextStyle(fontFamily: AppFonts.sans, color: p.bg, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}
