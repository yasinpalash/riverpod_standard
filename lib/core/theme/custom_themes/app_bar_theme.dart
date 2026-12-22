import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/system/system_ui_config.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';

/// Top app bar from the handoff: white, left-aligned title (17 / 600), ink
/// icons, no shadow, a 1 px divider underneath (measured on every screen). Status-bar icons follow the theme brightness.
class AppBarForTheme {
  AppBarForTheme._();

  static AppBarTheme fromScheme(ColorScheme s, AppColorsExtension c) =>
      AppBarTheme(
        backgroundColor: s.surfaceContainerLowest,
        foregroundColor: s.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: Border(bottom: BorderSide(color: c.divider)),
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.md,
        iconTheme: IconThemeData(color: s.onSurface),
        actionsIconTheme: IconThemeData(color: s.onSurface),
        titleTextStyle: AppTextStyles.headlineMedium.copyWith(
          color: s.onSurface,
        ),
        systemOverlayStyle: SystemUiConfig.overlayStyleFor(s.brightness),
      );
}
