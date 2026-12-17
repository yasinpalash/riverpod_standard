import 'package:material_ui/material_ui.dart';

/// Scheme-driven themes for surfaces and controls. Depth comes from the
/// `surfaceContainer*` roles instead of elevation shadows (Material 3).
class AppComponentThemes {
  AppComponentThemes._();

  static CardThemeData card(ColorScheme s) => CardThemeData(
    color: s.surfaceContainer,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: s.outlineVariant),
    ),
  );

  static DialogThemeData dialog(ColorScheme s) => DialogThemeData(
    backgroundColor: s.surfaceContainerHigh,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  );

  static BottomSheetThemeData bottomSheet(ColorScheme s) =>
      BottomSheetThemeData(
        backgroundColor: s.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      );

  static SnackBarThemeData snackBar(ColorScheme s) => SnackBarThemeData(
    backgroundColor: s.inverseSurface,
    contentTextStyle: TextStyle(color: s.onInverseSurface),
    actionTextColor: s.inversePrimary,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  static DividerThemeData divider(ColorScheme s) =>
      DividerThemeData(color: s.outlineVariant, thickness: 1, space: 1);

  static SwitchThemeData switchTheme(ColorScheme s) => SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith(
      (st) => st.contains(WidgetState.selected) ? s.onPrimary : s.outline,
    ),
    trackColor: WidgetStateProperty.resolveWith(
      (st) =>
          st.contains(WidgetState.selected)
              ? s.primary
              : s.surfaceContainerHigh,
    ),
  );

  static CheckboxThemeData checkbox(ColorScheme s) => CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith(
      (st) =>
          st.contains(WidgetState.selected) ? s.primary : Colors.transparent,
    ),
    checkColor: WidgetStatePropertyAll(s.onPrimary),
    side: BorderSide(color: s.outline, width: 1.5),
  );
}
