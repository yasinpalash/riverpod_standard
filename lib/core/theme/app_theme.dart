import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/theme/app_palette.dart';
import 'package:riverpod_standard/core/theme/app_colors_extension.dart';
import 'package:riverpod_standard/core/theme/custom_themes/app_bar_theme.dart';
import 'package:riverpod_standard/core/theme/custom_themes/app_text_styles.dart';
import 'package:riverpod_standard/core/theme/custom_themes/component_themes.dart';
import 'package:riverpod_standard/core/theme/custom_themes/elevated_button_theme.dart';
import 'package:riverpod_standard/core/theme/custom_themes/text_field_theme.dart';
import 'package:riverpod_standard/core/theme/custom_themes/text_theme.dart';

class AppTheme {
  AppTheme._();

  /// Explicit light/dark schemes. `fromSeed` only fills roles we do not
  /// define here; every role the design cares about is a named token.
  static ColorScheme _scheme(Brightness brightness) {
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    );
    if (brightness == Brightness.dark) {
      return base.copyWith(
        primary: AppColors.darkPrimary,
        onPrimary: AppColors.darkOnPrimary,
        primaryContainer: AppColors.darkPrimaryContainer,
        onPrimaryContainer: AppColors.darkOnPrimaryContainer,
        secondary: AppColors.lightGrey,
        onSecondary: AppColors.black,
        error: AppColors.darkError,
        onError: AppColors.black,
        surface: AppColors.darkSurface,
        onSurface: AppColors.white,
        surfaceContainer: AppColors.darkSurfaceContainer,
        surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
        outline: AppColors.darkOutline,
      );
    }
    return base.copyWith(
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightOnPrimaryContainer,
      secondary: AppColors.lightGrey,
      onSecondary: AppColors.black,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.black,
      surfaceContainer: AppColors.lightSurfaceContainer,
      surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
      outline: AppColors.lightOutline,
    );
  }

  static ThemeData get darkTheme {
    final scheme = _scheme(Brightness.dark);
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: scheme,
      extensions: const [AppColorsExtension.dark],
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: AppComponentThemes.card(scheme),
      dialogTheme: AppComponentThemes.dialog(scheme),
      bottomSheetTheme: AppComponentThemes.bottomSheet(scheme),
      snackBarTheme: AppComponentThemes.snackBar(scheme),
      dividerTheme: AppComponentThemes.divider(scheme),
      switchTheme: AppComponentThemes.switchTheme(scheme),
      checkboxTheme: AppComponentThemes.checkbox(scheme),
      textTheme: TextThemes.darkTextTheme,
      primaryTextTheme: TextThemes.primaryTextTheme,
      appBarTheme: AppBarForTheme.dark(scheme),
      elevatedButtonTheme: AppElevatedButtonTheme.fromScheme(scheme),
      inputDecorationTheme: AppTextFormFieldTheme.fromScheme(
        scheme,
        AppColorsExtension.dark,
      ),
    );
  }

  static ThemeData get lightTheme {
    final scheme = _scheme(Brightness.light);
    return ThemeData(
      brightness: Brightness.light,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: scheme,
      extensions: const [AppColorsExtension.light],
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: AppComponentThemes.card(scheme),
      dialogTheme: AppComponentThemes.dialog(scheme),
      bottomSheetTheme: AppComponentThemes.bottomSheet(scheme),
      snackBarTheme: AppComponentThemes.snackBar(scheme),
      dividerTheme: AppComponentThemes.divider(scheme),
      switchTheme: AppComponentThemes.switchTheme(scheme),
      checkboxTheme: AppComponentThemes.checkbox(scheme),
      textTheme: TextThemes.lightTextTheme,
      primaryTextTheme: TextThemes.primaryTextTheme,
      appBarTheme: AppBarForTheme.light(scheme),
      elevatedButtonTheme: AppElevatedButtonTheme.fromScheme(scheme),
      inputDecorationTheme: AppTextFormFieldTheme.fromScheme(
        scheme,
        AppColorsExtension.light,
      ),
    );
  }
}
