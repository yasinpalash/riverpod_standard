import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/system/system_ui_config.dart';
import 'package:riverpod_standard/core/theme/custom_themes/app_text_styles.dart';

class AppBarForTheme {
  AppBarForTheme._();

  static AppBarTheme _baseAppBarTheme({
    required Color backgroundColor,
    required Color iconColor,
    required Color titleColor,
    required Color surfaceTintColor,
    required double elevation,
    required Brightness systemOverlayBrightness,
  }) {
    return AppBarTheme(
      foregroundColor: Colors.transparent,
      surfaceTintColor: surfaceTintColor,
      elevation: elevation,
      backgroundColor: backgroundColor,
      iconTheme: IconThemeData(color: iconColor),
      titleTextStyle: AppTextStyles.displayMedium.copyWith(color: titleColor),
      actionsIconTheme: IconThemeData(color: iconColor),
      centerTitle: true,
      systemOverlayStyle: SystemUiConfig.overlayStyleFor(
        systemOverlayBrightness,
      ),
    );
  }

  static AppBarTheme light(ColorScheme scheme) => _baseAppBarTheme(
    backgroundColor: scheme.primary,
    iconColor: scheme.onPrimary,
    titleColor: scheme.onPrimary,
    surfaceTintColor: scheme.primary,
    elevation: 0,
    systemOverlayBrightness: Brightness.dark,
  );

  static AppBarTheme dark(ColorScheme scheme) => _baseAppBarTheme(
    backgroundColor: scheme.surface,
    iconColor: scheme.onSurface,
    titleColor: scheme.onSurface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    systemOverlayBrightness: Brightness.dark,
  );
}
