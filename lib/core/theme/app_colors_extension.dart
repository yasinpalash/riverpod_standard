import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_palette.dart';

/// Semantic colors, gradients and shadows that are not part of [ColorScheme].
/// Access via `context.appColors` (see `build_context_extensions.dart`).
///
/// Document-status rule from the handoff: amber = waiting on someone,
/// purple = back with the creator, green = done, blue = in progress,
/// red = refused, grey = ended. Badge text is always the status word, never
/// colour alone. Each tone has three values: the strong color (icons, dots),
/// a pale `*Container` background and a readable `on*Container` text color.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.returned,
    required this.onReturned,
    required this.returnedContainer,
    required this.onReturnedContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.neutral,
    required this.onNeutral,
    required this.neutralContainer,
    required this.onNeutralContainer,
    required this.brandTint,
    required this.onBrandTint,
    required this.primaryPressed,
    required this.muted,
    required this.placeholder,
    required this.divider,
    required this.dangerOutline,
    required this.warningSurface,
    required this.warningOutline,
    required this.endedContainer,
    required this.surfaceMuted,
    required this.borderStrong,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.primaryGradient,
    required this.heroGradient,
    required this.onHero,
    required this.cardShadow,
    required this.primaryGlow,
    required this.heroShadow,
  });

  /// Done (approved, posted, paid, received).
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;

  /// Waiting on someone (pending, pending approval, in transit).
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  /// Back with the creator (returned).
  final Color returned;
  final Color onReturned;
  final Color returnedContainer;
  final Color onReturnedContainer;

  /// In progress (confirmed, partially received).
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  /// Ended (draft, cancelled, closed, reversed).
  final Color neutral;
  final Color onNeutral;
  final Color neutralContainer;
  final Color onNeutralContainer;

  /// Very pale brand wash (selected chip, banner, active nav pill).
  final Color brandTint;
  final Color onBrandTint;

  /// Primary while pressed (handoff `primaryPressed`).
  final Color primaryPressed;

  /// Helper text, captions, inactive icons.
  final Color muted;

  /// Hint text inside empty fields.
  final Color placeholder;

  /// Hairlines between list rows (lighter than the field border).
  final Color divider;

  /// Border of the destructive button at rest.
  final Color dangerOutline;

  /// Offline banner: pale amber fill and its outline.
  final Color warningSurface;
  final Color warningOutline;

  /// Background of ended badges (CANCELLED, CLOSED, REVERSED).
  final Color endedContainer;

  /// Segmented-control track, pressed secondary button, DRAFT badge.
  final Color surfaceMuted;

  /// Field, secondary-button and unselected-chip border.
  final Color borderStrong;

  final Color skeletonBase;
  final Color skeletonHighlight;

  /// Blue gradient for the main call to action.
  final Gradient primaryGradient;

  /// Deep navy gradient behind hero summary cards.
  final Gradient heroGradient;

  /// Text/icon color on [heroGradient].
  final Color onHero;

  /// Elevation 1: soft card shadow.
  final List<BoxShadow> cardShadow;

  /// Soft blue glow under the primary call to action.
  final List<BoxShadow> primaryGlow;

  /// Blue halo under the navy hero card (measured on H01).
  final List<BoxShadow> heroShadow;

  /// CSS `linear-gradient(135deg, ...)`: the handoff's `gradientAngle`.
  static LinearGradient _linear(List<Color> colors) => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: colors,
    transform: const CssAngleGradientTransform(135),
  );

  static final light = AppColorsExtension(
    success: AppColors.success,
    onSuccess: AppColors.surface,
    successContainer: AppColors.successBg,
    onSuccessContainer: AppColors.successText,
    warning: AppColors.warning,
    onWarning: AppColors.surface,
    warningContainer: AppColors.warningBg,
    onWarningContainer: AppColors.warningText,
    returned: AppColors.returned,
    onReturned: AppColors.surface,
    returnedContainer: AppColors.returnedBg,
    onReturnedContainer: AppColors.returnedText,
    info: AppColors.primary,
    onInfo: AppColors.surface,
    infoContainer: AppColors.tint,
    onInfoContainer: AppColors.primaryPressed,
    neutral: AppColors.muted,
    onNeutral: AppColors.surface,
    neutralContainer: AppColors.surfaceMuted,
    onNeutralContainer: AppColors.neutralText,
    brandTint: AppColors.tint,
    onBrandTint: AppColors.primaryPressed,
    primaryPressed: AppColors.primaryPressed,
    muted: AppColors.muted,
    placeholder: AppColors.placeholder,
    divider: AppColors.divider,
    dangerOutline: AppColors.dangerOutline,
    warningSurface: AppColors.warningSurface,
    warningOutline: AppColors.warningOutline,
    endedContainer: AppColors.border,
    surfaceMuted: AppColors.surfaceMuted,
    borderStrong: AppColors.borderStrong,
    skeletonBase: AppColors.divider,
    skeletonHighlight: AppColors.tintSoft,
    primaryGradient: _linear([AppColors.primary, AppColors.accent]),
    heroGradient: _linear([AppColors.heroStart, AppColors.heroEnd]),
    onHero: AppColors.surface,
    cardShadow: [
      BoxShadow(
        color: AppColors.shadow.withValues(alpha: 0.06),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: AppColors.shadow.withValues(alpha: 0.04),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ],
    primaryGlow: [
      BoxShadow(
        color: AppColors.accent.withValues(alpha: 0.55),
        blurRadius: 24,
        spreadRadius: -8,
        offset: const Offset(0, 10),
      ),
    ],
    heroShadow: [
      BoxShadow(
        color: AppColors.accent.withValues(alpha: 0.28),
        blurRadius: 28,
        spreadRadius: -4,
        offset: const Offset(0, 10),
      ),
    ],
  );

  static final dark = AppColorsExtension(
    success: AppColors.darkSuccess,
    onSuccess: AppColors.darkGround,
    successContainer: AppColors.darkSuccessBg,
    onSuccessContainer: AppColors.darkSuccessText,
    warning: AppColors.darkWarning,
    onWarning: AppColors.darkGround,
    warningContainer: AppColors.darkWarningBg,
    onWarningContainer: AppColors.darkWarningText,
    returned: AppColors.darkReturned,
    onReturned: AppColors.darkGround,
    returnedContainer: AppColors.darkReturnedBg,
    onReturnedContainer: AppColors.darkReturnedText,
    info: AppColors.darkPrimary,
    onInfo: AppColors.darkOnPrimary,
    infoContainer: AppColors.darkTint,
    onInfoContainer: AppColors.darkPrimary,
    neutral: AppColors.darkMuted,
    onNeutral: AppColors.darkGround,
    neutralContainer: AppColors.darkSurfaceHigh,
    onNeutralContainer: AppColors.darkNeutralText,
    brandTint: AppColors.darkTint,
    onBrandTint: AppColors.darkPrimary,
    primaryPressed: AppColors.darkPrimaryPressed,
    muted: AppColors.darkMuted,
    placeholder: AppColors.darkPlaceholder,
    divider: AppColors.darkDivider,
    dangerOutline: AppColors.darkDangerOutline,
    warningSurface: AppColors.darkWarningSurface,
    warningOutline: AppColors.darkWarningOutline,
    endedContainer: AppColors.darkBorder,
    surfaceMuted: AppColors.darkSurfaceMuted,
    borderStrong: AppColors.darkBorderStrong,
    skeletonBase: AppColors.darkSurfaceHigh,
    skeletonHighlight: AppColors.darkBorder,
    primaryGradient: _linear([
      AppColors.darkPrimaryPressed,
      AppColors.darkPrimary,
    ]),
    heroGradient: _linear([AppColors.darkHeroStart, AppColors.darkHeroEnd]),
    onHero: AppColors.darkInk,
    cardShadow: const [],
    primaryGlow: const [],
    heroShadow: const [],
  );

  @override
  AppColorsExtension copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? returned,
    Color? onReturned,
    Color? returnedContainer,
    Color? onReturnedContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? neutral,
    Color? onNeutral,
    Color? neutralContainer,
    Color? onNeutralContainer,
    Color? brandTint,
    Color? onBrandTint,
    Color? primaryPressed,
    Color? muted,
    Color? placeholder,
    Color? divider,
    Color? dangerOutline,
    Color? warningSurface,
    Color? warningOutline,
    Color? endedContainer,
    Color? surfaceMuted,
    Color? borderStrong,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Gradient? primaryGradient,
    Gradient? heroGradient,
    Color? onHero,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? primaryGlow,
    List<BoxShadow>? heroShadow,
  }) {
    return AppColorsExtension(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      returned: returned ?? this.returned,
      onReturned: onReturned ?? this.onReturned,
      returnedContainer: returnedContainer ?? this.returnedContainer,
      onReturnedContainer: onReturnedContainer ?? this.onReturnedContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      neutral: neutral ?? this.neutral,
      onNeutral: onNeutral ?? this.onNeutral,
      neutralContainer: neutralContainer ?? this.neutralContainer,
      onNeutralContainer: onNeutralContainer ?? this.onNeutralContainer,
      brandTint: brandTint ?? this.brandTint,
      onBrandTint: onBrandTint ?? this.onBrandTint,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      muted: muted ?? this.muted,
      placeholder: placeholder ?? this.placeholder,
      divider: divider ?? this.divider,
      dangerOutline: dangerOutline ?? this.dangerOutline,
      warningSurface: warningSurface ?? this.warningSurface,
      warningOutline: warningOutline ?? this.warningOutline,
      endedContainer: endedContainer ?? this.endedContainer,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      borderStrong: borderStrong ?? this.borderStrong,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      heroGradient: heroGradient ?? this.heroGradient,
      onHero: onHero ?? this.onHero,
      cardShadow: cardShadow ?? this.cardShadow,
      primaryGlow: primaryGlow ?? this.primaryGlow,
      heroShadow: heroShadow ?? this.heroShadow,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    // Gradients and shadows switch halfway; colors blend.
    final pick = t < 0.5;
    return AppColorsExtension(
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      onSuccessContainer: l(onSuccessContainer, other.onSuccessContainer),
      warning: l(warning, other.warning),
      onWarning: l(onWarning, other.onWarning),
      warningContainer: l(warningContainer, other.warningContainer),
      onWarningContainer: l(onWarningContainer, other.onWarningContainer),
      returned: l(returned, other.returned),
      onReturned: l(onReturned, other.onReturned),
      returnedContainer: l(returnedContainer, other.returnedContainer),
      onReturnedContainer: l(onReturnedContainer, other.onReturnedContainer),
      info: l(info, other.info),
      onInfo: l(onInfo, other.onInfo),
      infoContainer: l(infoContainer, other.infoContainer),
      onInfoContainer: l(onInfoContainer, other.onInfoContainer),
      neutral: l(neutral, other.neutral),
      onNeutral: l(onNeutral, other.onNeutral),
      neutralContainer: l(neutralContainer, other.neutralContainer),
      onNeutralContainer: l(onNeutralContainer, other.onNeutralContainer),
      brandTint: l(brandTint, other.brandTint),
      onBrandTint: l(onBrandTint, other.onBrandTint),
      primaryPressed: l(primaryPressed, other.primaryPressed),
      muted: l(muted, other.muted),
      placeholder: l(placeholder, other.placeholder),
      divider: l(divider, other.divider),
      dangerOutline: l(dangerOutline, other.dangerOutline),
      warningSurface: l(warningSurface, other.warningSurface),
      warningOutline: l(warningOutline, other.warningOutline),
      endedContainer: l(endedContainer, other.endedContainer),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      borderStrong: l(borderStrong, other.borderStrong),
      skeletonBase: l(skeletonBase, other.skeletonBase),
      skeletonHighlight: l(skeletonHighlight, other.skeletonHighlight),
      primaryGradient:
          Gradient.lerp(primaryGradient, other.primaryGradient, t)!,
      heroGradient: Gradient.lerp(heroGradient, other.heroGradient, t)!,
      onHero: l(onHero, other.onHero),
      cardShadow: pick ? cardShadow : other.cardShadow,
      primaryGlow: pick ? primaryGlow : other.primaryGlow,
      heroShadow: pick ? heroShadow : other.heroShadow,
    );
  }
}

/// Turns a left-to-right [LinearGradient] into a CSS-style angled one: 0° points
/// up, 90° right, 135° to the bottom-right. Unlike corner-to-corner alignments,
/// the angle stays exactly 135° on a box that is not square, and the color
/// stops reach the corners, as in CSS.
class CssAngleGradientTransform extends GradientTransform {
  const CssAngleGradientTransform(this.degrees);

  final double degrees;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final theta = degrees * math.pi / 180;
    // Length of the CSS gradient line for this box.
    final length =
        (bounds.width * math.sin(theta)).abs() +
        (bounds.height * math.cos(theta)).abs();
    final c = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..rotateZ(theta - math.pi / 2)
      ..scaleByDouble(length / bounds.width, 1, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}
