import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';

/// Fields from the handoff: white fill, hairline border, 2 px blue border when
/// focused, 2 px red border with an inline message on error, grey when
/// disabled. 48 high, radius 14, border #CBD5E1 (measured on the board and
/// screens; the JSON `border` #E2E8F0 is only used for the disabled field).
class AppTextFormFieldTheme {
  AppTextFormFieldTheme._();

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  /// Built from the active [ColorScheme] / semantic colors so light/dark
  /// follow the theme.
  static InputDecorationTheme fromScheme(ColorScheme s, AppColorsExtension c) =>
      InputDecorationTheme(
        filled: true,
        fillColor: s.surfaceContainerLowest,
        errorMaxLines: 3,
        contentPadding: const EdgeInsets.symmetric(
          // 22 px line + 2 × 13 = 48, the board's field height.
          vertical: AppSpacing.compact + 1,
          horizontal: AppSpacing.md,
        ),
        prefixIconColor: c.muted,
        suffixIconColor: c.muted,
        labelStyle: AppTextStyles.bodyMedium.copyWith(color: c.muted),
        floatingLabelStyle: AppTextStyles.labelLarge.copyWith(color: s.primary),
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: c.placeholder),
        helperStyle: AppTextStyles.bodySmall.copyWith(color: c.muted),
        counterStyle: AppTextStyles.bodySmall.copyWith(color: c.muted),
        errorStyle: AppTextStyles.bodySmall.copyWith(color: s.error),
        border: _border(c.borderStrong),
        enabledBorder: _border(c.borderStrong),
        focusedBorder: _border(s.primary, 2),
        errorBorder: _border(s.error, 2),
        focusedErrorBorder: _border(s.error, 2),
        disabledBorder: _border(s.outlineVariant),
      );
}
