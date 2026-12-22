import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_palette.dart';
import 'package:neos_finance/core/theme/custom_themes/app_bar_theme.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/theme/custom_themes/button_themes.dart';
import 'package:neos_finance/core/theme/custom_themes/component_themes.dart';
import 'package:neos_finance/core/theme/custom_themes/text_field_theme.dart';
import 'package:neos_finance/core/theme/custom_themes/text_theme.dart';

/// The "Ledger" design system (docs/Mobile-Handoff-ui.pdf): soft sky blue for
/// every action, white cards on a pale grey-blue page, slate text, Nunito.
class AppTheme {
  AppTheme._();

  /// Every role is a named token (no `fromSeed`), so nothing is derived
  /// from a seed color behind the designer's back.
  static const ColorScheme _light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.surface,
    primaryContainer: AppColors.tint,
    onPrimaryContainer: AppColors.primaryPressed,
    secondary: AppColors.text2,
    onSecondary: AppColors.surface,
    secondaryContainer: AppColors.divider,
    onSecondaryContainer: AppColors.ink,
    tertiary: AppColors.returned,
    onTertiary: AppColors.surface,
    tertiaryContainer: AppColors.returnedBg,
    onTertiaryContainer: AppColors.returnedText,
    error: AppColors.danger,
    onError: AppColors.surface,
    errorContainer: AppColors.dangerBg,
    onErrorContainer: AppColors.dangerText,
    surface: AppColors.ground,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.text2,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainerHighest: AppColors.divider,
    outline: AppColors.muted,
    outlineVariant: AppColors.border,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.surface,
    inversePrimary: AppColors.darkPrimary,
    surfaceTint: Colors.transparent,
    scrim: AppColors.ink,
    shadow: AppColors.shadow,
  );

  /// Derived: the handoff defines light only. See [AppColors] dark section.
  static const ColorScheme _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkTint,
    onPrimaryContainer: AppColors.darkPrimary,
    secondary: AppColors.darkText2,
    onSecondary: AppColors.darkGround,
    secondaryContainer: AppColors.darkSurfaceHigh,
    onSecondaryContainer: AppColors.darkInk,
    tertiary: AppColors.darkReturned,
    onTertiary: AppColors.darkGround,
    tertiaryContainer: AppColors.darkReturnedBg,
    onTertiaryContainer: AppColors.darkReturnedText,
    error: AppColors.darkDanger,
    onError: AppColors.darkGround,
    errorContainer: AppColors.darkDangerBg,
    onErrorContainer: AppColors.darkDangerText,
    surface: AppColors.darkGround,
    onSurface: AppColors.darkInk,
    onSurfaceVariant: AppColors.darkText2,
    surfaceContainerLowest: AppColors.darkSurface,
    surfaceContainerLow: AppColors.darkSurface,
    surfaceContainer: AppColors.darkSurface,
    surfaceContainerHigh: AppColors.darkSurfaceHigh,
    surfaceContainerHighest: AppColors.darkSurfaceHigh,
    outline: AppColors.darkMuted,
    outlineVariant: AppColors.darkBorder,
    inverseSurface: AppColors.darkInk,
    onInverseSurface: AppColors.darkGround,
    inversePrimary: AppColors.primary,
    surfaceTint: Colors.transparent,
    scrim: AppColors.darkGround,
    shadow: AppColors.shadow,
  );

  static ThemeData get lightTheme => _build(_light, AppColorsExtension.light);

  static ThemeData get darkTheme => _build(_dark, AppColorsExtension.dark);

  static ThemeData _build(ColorScheme s, AppColorsExtension c) {
    final text = TextThemes.forScheme(s);
    return ThemeData(
      useMaterial3: true,
      brightness: s.brightness,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: s,
      extensions: [c],
      scaffoldBackgroundColor: s.surface,
      canvasColor: s.surface,
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarForTheme.fromScheme(s, c),
      elevatedButtonTheme: AppButtonThemes.elevated(s, c),
      filledButtonTheme: AppButtonThemes.filled(s, c),
      outlinedButtonTheme: AppButtonThemes.outlined(s, c),
      textButtonTheme: AppButtonThemes.text(s, c),
      inputDecorationTheme: AppTextFormFieldTheme.fromScheme(s, c),
      cardTheme: AppComponentThemes.card(s, c),
      dialogTheme: AppComponentThemes.dialog(s, c),
      bottomSheetTheme: AppComponentThemes.bottomSheet(s, c),
      snackBarTheme: AppComponentThemes.snackBar(s),
      dividerTheme: AppComponentThemes.divider(c),
      switchTheme: AppComponentThemes.switchTheme(s),
      checkboxTheme: AppComponentThemes.checkbox(s),
      radioTheme: AppComponentThemes.radio(s),
      chipTheme: AppComponentThemes.chip(s, c),
      navigationBarTheme: AppComponentThemes.navigationBar(s, c),
      tabBarTheme: AppComponentThemes.tabBar(s, c),
      progressIndicatorTheme: AppComponentThemes.progress(s, c),
      listTileTheme: AppComponentThemes.listTile(s, c),
      badgeTheme: AppComponentThemes.badge(s),
      drawerTheme: AppComponentThemes.drawer(s),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: s.primary,
        selectionColor: s.primary.withValues(alpha: 0.25),
        selectionHandleColor: s.primary,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: s.primary.withValues(alpha: 0.06),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
