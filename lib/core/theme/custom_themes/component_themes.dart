import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';

/// Scheme-driven themes for surfaces and controls. Surfaces are white on the
/// grey page (`surface`); depth is a hairline border plus the soft
/// `AppColorsExtension.cardShadow`, not Material elevation.
class AppComponentThemes {
  AppComponentThemes._();

  /// White, radius 20, 1 px #EDF1F6 border (screens); add
  /// `appColors.cardShadow` where a card floats on the page.
  static CardThemeData card(ColorScheme s, AppColorsExtension c) =>
      CardThemeData(
        color: s.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: c.divider),
        ),
      );

  static DialogThemeData dialog(ColorScheme s, AppColorsExtension c) =>
      DialogThemeData(
        backgroundColor: s.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        titleTextStyle: AppTextStyles.headlineMedium.copyWith(
          color: s.onSurface,
        ),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: s.onSurfaceVariant,
        ),
      );

  /// Slides up with a handle; the scrim is ink at 55 %.
  static BottomSheetThemeData bottomSheet(
    ColorScheme s,
    AppColorsExtension c,
  ) => BottomSheetThemeData(
    backgroundColor: s.surfaceContainerLowest,
    modalBackgroundColor: s.surfaceContainerLowest,
    surfaceTintColor: Colors.transparent,
    modalBarrierColor: s.scrim.withValues(alpha: 0.55),
    elevation: 0,
    showDragHandle: true,
    dragHandleColor: c.borderStrong,
    dragHandleSize: const Size(36, 4),
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
  );

  /// Toast: ink background, white text, shown 3 s.
  static SnackBarThemeData snackBar(ColorScheme s) => SnackBarThemeData(
    backgroundColor: s.inverseSurface,
    contentTextStyle: AppTextStyles.bodyMedium.copyWith(
      color: s.onInverseSurface,
    ),
    actionTextColor: s.inversePrimary,
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
  );

  static DividerThemeData divider(AppColorsExtension c) =>
      DividerThemeData(color: c.divider, thickness: 1, space: 1);

  static SwitchThemeData switchTheme(ColorScheme s) {
    final light = s.brightness == Brightness.light;
    return SwitchThemeData(
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbColor: WidgetStateProperty.resolveWith(
        (st) =>
            st.contains(WidgetState.selected)
                ? s.onPrimary
                : (light ? s.surfaceContainerLowest : s.onSurfaceVariant),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (st) =>
            st.contains(WidgetState.selected) ? s.primary : s.outlineVariant,
      ),
    );
  }

  static CheckboxThemeData checkbox(ColorScheme s) => CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    fillColor: WidgetStateProperty.resolveWith(
      (st) =>
          st.contains(WidgetState.selected) ? s.primary : Colors.transparent,
    ),
    checkColor: WidgetStatePropertyAll(s.onPrimary),
    side: BorderSide(color: s.outline, width: 1.5),
  );

  static RadioThemeData radio(ColorScheme s) => RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith(
      (st) => st.contains(WidgetState.selected) ? s.primary : s.outline,
    ),
  );

  /// Filter chips (P02): pill, #CBD5E1 border, ink text; selected = tint fill,
  /// 1 px blue border, blue text and check.
  static ChipThemeData chip(ColorScheme s, AppColorsExtension c) =>
      ChipThemeData(
        backgroundColor: s.surfaceContainerLowest,
        selectedColor: c.brandTint,
        disabledColor: c.divider,
        checkmarkColor: s.primary,
        // Chips resolve the label's color per state, not a whole
        // WidgetStateTextStyle (that loses the font and the color).
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: WidgetStateColor.resolveWith(
            (st) => st.contains(WidgetState.selected) ? s.primary : s.onSurface,
          ),
        ),
        secondaryLabelStyle: AppTextStyles.labelLarge.copyWith(
          color: c.onBrandTint,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (st) => BorderSide(
            color:
                st.contains(WidgetState.selected) ? s.primary : c.borderStrong,
          ),
        ),
        elevation: 0,
        pressElevation: 0,
        showCheckmark: true,
      );

  /// Material `NavigationBar` fallback, styled like `AppBottomNav`: white,
  /// no indicator pill, active blue + bold, inactive muted, 11 px labels.
  static NavigationBarThemeData navigationBar(
    ColorScheme s,
    AppColorsExtension c,
  ) => NavigationBarThemeData(
    height: 64,
    elevation: 0,
    backgroundColor: s.surfaceContainerLowest,
    surfaceTintColor: Colors.transparent,
    indicatorColor: Colors.transparent,
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    iconTheme: WidgetStateProperty.resolveWith(
      (st) => IconThemeData(
        size: 22,
        color: st.contains(WidgetState.selected) ? s.primary : c.muted,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (st) => AppTextStyles.navLabel
          .withWeight(
            st.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
          )
          .copyWith(
            color: st.contains(WidgetState.selected) ? s.primary : c.muted,
          ),
    ),
  );

  /// Segmented tabs (Pending | Returned | All): wrap the `TabBar` in a
  /// `surfaceMuted` container with radius 14; the selected tab is white
  /// (radius 10), ink text; the others are text-2.
  static TabBarThemeData tabBar(ColorScheme s, AppColorsExtension c) =>
      TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: s.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          boxShadow: c.cardShadow,
        ),
        labelColor: s.onSurface,
        unselectedLabelColor: s.onSurfaceVariant,
        labelStyle: AppTextStyles.labelLarge,
        unselectedLabelStyle: AppTextStyles.labelLarge,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      );

  static ProgressIndicatorThemeData progress(
    ColorScheme s,
    AppColorsExtension c,
  ) => ProgressIndicatorThemeData(
    color: s.primary,
    linearTrackColor: c.brandTint,
    circularTrackColor: Colors.transparent,
    refreshBackgroundColor: s.surfaceContainerLowest,
  );

  static ListTileThemeData listTile(ColorScheme s, AppColorsExtension c) =>
      ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        minVerticalPadding: AppSpacing.compact,
        iconColor: s.onSurfaceVariant,
        textColor: s.onSurface,
        titleTextStyle: AppTextStyles.titleSmall.copyWith(color: s.onSurface),
        subtitleTextStyle: AppTextStyles.bodySmall.copyWith(color: c.muted),
      );

  static BadgeThemeData badge(ColorScheme s) => BadgeThemeData(
    backgroundColor: s.error,
    textColor: s.onError,
    textStyle: AppTextStyles.labelSmall.withWeight(FontWeight.w700),
  );

  static DrawerThemeData drawer(ColorScheme s) => DrawerThemeData(
    backgroundColor: s.surfaceContainerLowest,
    surfaceTintColor: Colors.transparent,
    scrimColor: s.scrim.withValues(alpha: 0.55),
  );
}
