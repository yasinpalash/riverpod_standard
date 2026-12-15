import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Typography tokens named after Material 3 text roles.
///
/// Colors are intentionally NOT set here; they come from the theme layer
/// (`TextThemes`), so light/dark modes work. In widgets, prefer
/// `Theme.of(context).textTheme.<role>` over accessing these directly.
class AppTextStyles {
  AppTextStyles._();

  // ─── SINGLE POINT OF CHANGE — swap font here only ───────────
  static final String? fontFamily = GoogleFonts.roboto().fontFamily;

  static TextStyle _font(
    double size,
    FontWeight weight, {
    double? letterSpacing,
    double? height,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    height: height,
  );

  // ─── Display ────────────────────────────────────────────────
  static final TextStyle displayLarge = _font(
    24,
    FontWeight.w700,
    height: 1.25,
  );
  static final TextStyle displayMedium = _font(
    22,
    FontWeight.w700,
    height: 1.25,
  );
  static final TextStyle displaySmall = _font(20, FontWeight.w600, height: 1.3);

  // ─── Headline ───────────────────────────────────────────────
  static final TextStyle headlineLarge = _font(
    22,
    FontWeight.w600,
    height: 1.3,
  );
  static final TextStyle headlineMedium = _font(
    18,
    FontWeight.w500,
    height: 1.35,
  );
  static final TextStyle headlineSmall = _font(
    16,
    FontWeight.w600,
    height: 1.4,
  );

  // ─── Title ──────────────────────────────────────────────────
  static final TextStyle titleLarge = _font(
    16,
    FontWeight.w500,
    letterSpacing: 0.15,
    height: 1.4,
  );
  static final TextStyle titleMedium = _font(
    14,
    FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.45,
  );
  static final TextStyle titleSmall = _font(
    12,
    FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.5,
  );

  // ─── Body ───────────────────────────────────────────────────
  static final TextStyle bodyLarge = _font(16, FontWeight.w500, height: 1.5);
  static final TextStyle bodyMedium = _font(14, FontWeight.w400, height: 1.5);
  static final TextStyle bodySmall = _font(12, FontWeight.w300, height: 1.5);

  // ─── Label ──────────────────────────────────────────────────
  static final TextStyle labelLarge = _font(
    14,
    FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.4,
  );
  static final TextStyle labelMedium = _font(
    12,
    FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.4,
  );
  static final TextStyle labelSmall = _font(10, FontWeight.w300, height: 1.4);

  // ─── TextTheme (colorless) ──────────────────────────────────
  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
