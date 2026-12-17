import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/theme/app_colors_extension.dart';

class AppTextFormFieldTheme {
  AppTextFormFieldTheme._();

  static InputDecorationTheme _baseInputDecorationTheme({
    required Color labelColor,
    required Color hintColor,
    required Color errorColor,
    required Color focusedErrorColor,
    required Color prefixIconColor,
    required Color suffixIconColor,
    required Color borderColor,
    required Color enabledBorderColor,
    required Color focusedBorderColor,
    required Color errorBorderColor,
    required Color focusedErrorBorderColor,
    required BorderRadius borderRadius,
    required EdgeInsetsGeometry contentPadding,
  }) {
    return InputDecorationTheme(
      errorMaxLines: 3,
      prefixIconColor: prefixIconColor,
      suffixIconColor: suffixIconColor,
      labelStyle: TextStyle(fontSize: 14, color: labelColor),
      hintStyle: TextStyle(fontSize: 14, color: hintColor),
      errorStyle: TextStyle(fontSize: 12, color: errorColor),
      floatingLabelStyle: TextStyle(color: labelColor.withValues(alpha: 0.8)),
      border: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: enabledBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: focusedBorderColor),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: errorBorderColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: focusedErrorBorderColor),
      ),
      contentPadding: contentPadding,
    );
  }

  /// Built from the active [ColorScheme] / semantic colors so light/dark
  /// follow the theme.
  static InputDecorationTheme fromScheme(
    ColorScheme scheme,
    AppColorsExtension appColors,
  ) => _baseInputDecorationTheme(
    labelColor: scheme.onSurface,
    hintColor: scheme.onSurface.withValues(alpha: 0.6),
    errorColor: scheme.error,
    focusedErrorColor: appColors.warning,
    prefixIconColor: scheme.outline,
    suffixIconColor: scheme.outline,
    borderColor: scheme.outline,
    enabledBorderColor: scheme.outline,
    focusedBorderColor: scheme.onSurface,
    errorBorderColor: scheme.error,
    focusedErrorBorderColor: appColors.warning,
    borderRadius: BorderRadius.circular(14),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
  );
}
