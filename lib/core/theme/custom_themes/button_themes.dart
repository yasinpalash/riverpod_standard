import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';

/// Button states from the handoff: default, pressed, disabled (loading is a
/// widget concern, see `AppButton`).
///
/// * Primary   → `ElevatedButton` / `FilledButton` (solid blue, darker pressed)
/// * Secondary → `OutlinedButton` (white, hairline border, grey pressed)
/// * Text      → `TextButton`
/// * Destructive → `AppButtonStyles.destructive(...)` on an `OutlinedButton`
class AppButtonThemes {
  AppButtonThemes._();

  static const _minSize = Size(64, AppTouch.button);
  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.relaxed,
    vertical: AppSpacing.compact,
  );
  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
  );

  static ButtonStyle _primary(ColorScheme s, AppColorsExtension c) =>
      ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: const WidgetStatePropertyAll(_minSize),
        padding: const WidgetStatePropertyAll(_padding),
        shape: WidgetStatePropertyAll(_shape),
        textStyle: WidgetStatePropertyAll(AppTextStyles.button),
        splashFactory: NoSplash.splashFactory,
        backgroundColor: WidgetStateProperty.resolveWith(
          (st) =>
              st.contains(WidgetState.disabled)
                  ? c.borderStrong
                  : st.contains(WidgetState.pressed)
                  ? c.primaryPressed
                  : s.primary,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (st) =>
              st.contains(WidgetState.disabled)
                  ? s.onSurfaceVariant
                  : s.onPrimary,
        ),
      );

  static ElevatedButtonThemeData elevated(
    ColorScheme s,
    AppColorsExtension c,
  ) => ElevatedButtonThemeData(style: _primary(s, c));

  static FilledButtonThemeData filled(ColorScheme s, AppColorsExtension c) =>
      FilledButtonThemeData(style: _primary(s, c));

  static OutlinedButtonThemeData outlined(
    ColorScheme s,
    AppColorsExtension c,
  ) => OutlinedButtonThemeData(
    style: ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(_minSize),
      padding: const WidgetStatePropertyAll(_padding),
      shape: WidgetStatePropertyAll(_shape),
      textStyle: WidgetStatePropertyAll(AppTextStyles.button),
      splashFactory: NoSplash.splashFactory,
      backgroundColor: WidgetStateProperty.resolveWith(
        (st) =>
            st.contains(WidgetState.pressed)
                ? c.surfaceMuted
                : s.surfaceContainerLowest,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (st) => st.contains(WidgetState.disabled) ? c.placeholder : s.onSurface,
      ),
      side: WidgetStateProperty.resolveWith(
        (st) => BorderSide(
          color:
              st.contains(WidgetState.disabled)
                  ? c.divider
                  : st.contains(WidgetState.pressed)
                  ? c.placeholder
                  : c.borderStrong,
        ),
      ),
    ),
  );

  static TextButtonThemeData text(
    ColorScheme s,
    AppColorsExtension c,
  ) => TextButtonThemeData(
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(AppTouch.min, AppTouch.min),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.compact),
      ),
      shape: WidgetStatePropertyAll(_shape),
      textStyle: WidgetStatePropertyAll(AppTextStyles.button),
      splashFactory: NoSplash.splashFactory,
      foregroundColor: WidgetStateProperty.resolveWith(
        (st) => st.contains(WidgetState.disabled) ? c.placeholder : s.primary,
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (st) =>
            st.contains(WidgetState.pressed) ? c.brandTint : Colors.transparent,
      ),
    ),
  );
}

/// Extra button styles that are not the default of a Material button.
class AppButtonStyles {
  AppButtonStyles._();

  /// Reject / delete. White with a red outline; fills red while pressed.
  /// Use on an `OutlinedButton`:
  /// `OutlinedButton(style: AppButtonStyles.destructive(context.colors, context.appColors), ...)`.
  static ButtonStyle destructive(
    ColorScheme s,
    AppColorsExtension c,
  ) => OutlinedButton.styleFrom().copyWith(
    elevation: const WidgetStatePropertyAll(0),
    minimumSize: const WidgetStatePropertyAll(Size(64, AppTouch.button)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
    ),
    textStyle: WidgetStatePropertyAll(AppTextStyles.button),
    splashFactory: NoSplash.splashFactory,
    backgroundColor: WidgetStateProperty.resolveWith(
      (st) =>
          st.contains(WidgetState.pressed) ? s.error : s.surfaceContainerLowest,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (st) =>
          st.contains(WidgetState.disabled)
              ? c.placeholder
              : st.contains(WidgetState.pressed)
              ? s.onError
              : s.error,
    ),
    side: WidgetStateProperty.resolveWith(
      (st) => BorderSide(
        color:
            st.contains(WidgetState.disabled)
                ? c.divider
                : st.contains(WidgetState.pressed)
                ? s.error
                : c.dangerOutline,
      ),
    ),
  );
}
