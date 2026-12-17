import 'package:material_ui/material_ui.dart';

class AppElevatedButtonTheme {
  AppElevatedButtonTheme._();

  static ElevatedButtonThemeData _baseTheme({
    required Color defaultTextColor,
    required Color disabledTextColor,
    required Color defaultBackgroundColor,
    required Color disabledBackgroundColor,
    required Color borderColor,
    required EdgeInsetsGeometry padding,
    required BorderRadius borderRadius,
  }) {
    return ElevatedButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        foregroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) =>
              states.contains(WidgetState.disabled)
                  ? disabledTextColor
                  : defaultTextColor,
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>(
          (states) =>
              states.contains(WidgetState.disabled)
                  ? disabledBackgroundColor
                  : defaultBackgroundColor,
        ),
        side: WidgetStateProperty.all(BorderSide(color: borderColor)),
        padding: WidgetStatePropertyAll(padding),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
    );
  }

  /// Built from the active [ColorScheme] so light/dark follow the theme.
  static ElevatedButtonThemeData fromScheme(ColorScheme scheme) => _baseTheme(
    defaultTextColor: scheme.onPrimary,
    disabledTextColor: scheme.onSurface.withValues(alpha: 0.38),
    defaultBackgroundColor: scheme.primary,
    disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
    borderColor: scheme.primary,
    padding: const EdgeInsets.symmetric(vertical: 18),
    borderRadius: BorderRadius.circular(12),
  );
}
