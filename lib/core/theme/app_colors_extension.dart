import 'package:material_ui/material_ui.dart';

/// Semantic colors that are not part of [ColorScheme].
/// Access via `context.appColors` (see `build_context_extensions.dart`).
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
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.brandTint,
    required this.onBrandTint,
    required this.successTint,
    required this.onSuccessTint,
    required this.warningTint,
    required this.onWarningTint,
    required this.infoTint,
    required this.onInfoTint,
    required this.errorTint,
    required this.onErrorTint,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  /// Very pale washes (banners, chips, section headers) with a readable
  /// foreground. Lighter than the `*Container` roles above.
  final Color brandTint;
  final Color onBrandTint;
  final Color successTint;
  final Color onSuccessTint;
  final Color warningTint;
  final Color onWarningTint;
  final Color infoTint;
  final Color onInfoTint;
  final Color errorTint;
  final Color onErrorTint;

  static const light = AppColorsExtension(
    success: Color(0xFF2E7D32),
    onSuccess: Colors.white,
    successContainer: Color(0xFFA5D6A7),
    onSuccessContainer: Color(0xFF1B5E20),
    warning: Color(0xFFED6C02),
    onWarning: Color(0xFF1A1100),
    warningContainer: Color(0xFFFFCC80),
    onWarningContainer: Color(0xFF4A2300),
    info: Color(0xFF0277BD),
    onInfo: Colors.white,
    infoContainer: Color(0xFF81D4FA),
    onInfoContainer: Color(0xFF003C66),
    brandTint: Color(0xFFEFF6FC),
    onBrandTint: Color(0xFF004E80),
    successTint: Color(0xFFE6F5EA),
    onSuccessTint: Color(0xFF1B6B37),
    warningTint: Color(0xFFFDF4DD),
    onWarningTint: Color(0xFF7A5710),
    infoTint: Color(0xFFE3F1FD),
    onInfoTint: Color(0xFF0F5FA8),
    errorTint: Color(0xFFFCEBE3),
    onErrorTint: Color(0xFFA63E16),
  );

  static const dark = AppColorsExtension(
    success: Color(0xFF81C784),
    onSuccess: Color(0xFF0B3D0E),
    successContainer: Color(0xFF1B5E20),
    onSuccessContainer: Color(0xFFC8E6C9),
    warning: Color(0xFFFFB74D),
    onWarning: Color(0xFF4A2300),
    warningContainer: Color(0xFF8F3A00),
    onWarningContainer: Color(0xFFFFE0B2),
    info: Color(0xFF4FC3F7),
    onInfo: Color(0xFF002F4A),
    infoContainer: Color(0xFF01579B),
    onInfoContainer: Color(0xFFB3E5FC),
    brandTint: Color(0xFF192730),
    onBrandTint: Color(0xFF7CC0F5),
    successTint: Color(0xFF1F3C2A),
    onSuccessTint: Color(0xFF6EE7A0),
    warningTint: Color(0xFF45351B),
    onWarningTint: Color(0xFFFBBF24),
    infoTint: Color(0xFF213241),
    onInfoTint: Color(0xFF7CC0F5),
    errorTint: Color(0xFF442525),
    onErrorTint: Color(0xFFFCA5A5),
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
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? brandTint,
    Color? onBrandTint,
    Color? successTint,
    Color? onSuccessTint,
    Color? warningTint,
    Color? onWarningTint,
    Color? infoTint,
    Color? onInfoTint,
    Color? errorTint,
    Color? onErrorTint,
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
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      brandTint: brandTint ?? this.brandTint,
      onBrandTint: onBrandTint ?? this.onBrandTint,
      successTint: successTint ?? this.successTint,
      onSuccessTint: onSuccessTint ?? this.onSuccessTint,
      warningTint: warningTint ?? this.warningTint,
      onWarningTint: onWarningTint ?? this.onWarningTint,
      infoTint: infoTint ?? this.infoTint,
      onInfoTint: onInfoTint ?? this.onInfoTint,
      errorTint: errorTint ?? this.errorTint,
      onErrorTint: onErrorTint ?? this.onErrorTint,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColorsExtension(
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      onSuccessContainer: l(onSuccessContainer, other.onSuccessContainer),
      warning: l(warning, other.warning),
      onWarning: l(onWarning, other.onWarning),
      warningContainer: l(warningContainer, other.warningContainer),
      onWarningContainer: l(onWarningContainer, other.onWarningContainer),
      info: l(info, other.info),
      onInfo: l(onInfo, other.onInfo),
      infoContainer: l(infoContainer, other.infoContainer),
      onInfoContainer: l(onInfoContainer, other.onInfoContainer),
      brandTint: l(brandTint, other.brandTint),
      onBrandTint: l(onBrandTint, other.onBrandTint),
      successTint: l(successTint, other.successTint),
      onSuccessTint: l(onSuccessTint, other.onSuccessTint),
      warningTint: l(warningTint, other.warningTint),
      onWarningTint: l(onWarningTint, other.onWarningTint),
      infoTint: l(infoTint, other.infoTint),
      onInfoTint: l(onInfoTint, other.onInfoTint),
      errorTint: l(errorTint, other.errorTint),
      onErrorTint: l(onErrorTint, other.onErrorTint),
    );
  }
}
