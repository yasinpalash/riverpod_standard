import 'package:material_ui/material_ui.dart';

/// Typography tokens from the handoff, named after Material 3 text roles.
/// Font: Nunito (bundled variable font, see pubspec.yaml).
///
/// Handoff roles → Material roles
///
/// | Handoff        | size / line / weight | Material role              |
/// |----------------|----------------------|----------------------------|
/// | display        | 32 / 40 / 800        | `displayLarge`             |
/// | amountL        | 28 / 32 / 700        | `displayMedium`, [amount]  |
/// | title          | 22 / 28 / 700        | `titleLarge`, `headlineLarge` |
/// | headline       | 17 / 24 / 600        | `titleMedium`, `headlineMedium` |
/// | body           | 15 / 22 / 400        | `bodyLarge`, `bodyMedium`  |
/// | label          | 13 / 18 / 600        | `labelLarge`, `labelMedium`|
/// | body small     | 13 / 18 / 400        | `bodySmall`                |
/// | caption        | 12 / 16 / 500        | `labelSmall`               |
///
/// Colors are intentionally NOT set here; they come from the theme layer
/// (`TextThemes`), so light/dark modes work. In widgets, prefer
/// `Theme.of(context).textTheme.<role>` over accessing these directly.
class AppTextStyles {
  AppTextStyles._();

  // ─── SINGLE POINT OF CHANGE — swap font here only ───────────
  static const String fontFamily = 'Nunito';

  /// Numbers are tabular so columns of amounts line up. Nunito's digits are
  /// already equal width; the feature keeps that if the font is swapped.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle _font(double size, int weight, double lineHeight) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        // The font is variable: set the weight axis explicitly.
        fontVariations: [FontVariation.weight(weight.toDouble())],
        height: lineHeight / size,
        fontFeatures: tabular,
      );

  // ─── Display ────────────────────────────────────────────────
  static final TextStyle displayLarge = _font(32, 800, 40);
  static final TextStyle displayMedium = _font(28, 700, 32);
  static final TextStyle displaySmall = _font(22, 700, 28);

  // ─── Headline ───────────────────────────────────────────────
  /// Page title on full-screen forms ("Sign in"): the board's Display 28/34.
  static final TextStyle headlineLarge = _font(28, 700, 34);
  static final TextStyle headlineMedium = _font(17, 600, 24);
  static final TextStyle headlineSmall = _font(17, 600, 24);

  // ─── Title ──────────────────────────────────────────────────
  static final TextStyle titleLarge = _font(22, 700, 28);
  static final TextStyle titleMedium = _font(17, 600, 24);
  static final TextStyle titleSmall = _font(15, 600, 22);

  // ─── Body ───────────────────────────────────────────────────
  static final TextStyle bodyLarge = _font(15, 400, 22);
  static final TextStyle bodyMedium = _font(15, 400, 22);
  static final TextStyle bodySmall = _font(13, 400, 18);

  // ─── Label ──────────────────────────────────────────────────
  static final TextStyle labelLarge = _font(13, 600, 18);
  static final TextStyle labelMedium = _font(13, 600, 18);
  static final TextStyle labelSmall = _font(12, 500, 16);

  /// Money and quantities (28 / 32 / 700, tabular). Show amounts with BDT
  /// lakh/crore grouping and 2 decimals, e.g. `BDT 1,24,560.00`.
  static final TextStyle amount = _font(28, 700, 32);

  /// Title of full-screen states (X01 "You're offline"): 24 / 700.
  static final TextStyle stateTitle = _font(24, 700, 30);

  /// Counts in Home's "Pending by type" tiles (H01, measured).
  static final TextStyle tileCount = _font(20, 800, 24);

  /// App name on the splash (A00): 26 / 800.
  static final TextStyle brand = _font(26, 800, 32);

  /// Button labels (15 / 20 / 700).
  static final TextStyle button = _font(15, 700, 20);

  /// Compact button and dialog actions ("Open inbox", "Keep"): 14 / 600.
  static final TextStyle buttonCompact = _font(14, 600, 20);

  /// Bottom-navigation label (board: 11 px).
  static final TextStyle navLabel = _font(11, 600, 16);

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

/// Nunito is a variable font: the rendered weight comes from the `wght`
/// axis, so `copyWith(fontWeight: ...)` alone does not change it. Use
/// `style.withWeight(FontWeight.w700)`, which sets both.
extension AppFontWeight on TextStyle {
  TextStyle withWeight(FontWeight weight) => copyWith(
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
  );
}
