import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/theme/app_colors_extension.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';

extension BuildContextX on BuildContext {
  // ── Theme shortcuts ──
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colors => theme.colorScheme;
  bool get isDarkMode => theme.brightness == Brightness.dark;

  /// Semantic colors (success / warning / info), light/dark aware.
  AppColorsExtension get appColors =>
      theme.extension<AppColorsExtension>() ??
      (isDarkMode ? AppColorsExtension.dark : AppColorsExtension.light);

  void dismissKeyboard() {
    final focusScope = FocusScope.of(this);
    if (!focusScope.hasPrimaryFocus) {
      focusScope.unfocus();
    }
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    String message, {
    Color? backgroundColor,
    SnackBarBehavior behavior = SnackBarBehavior.floating,
  }) {
    final messenger = ScaffoldMessenger.of(this);
    messenger.hideCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: behavior,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showErrorSnackBar(
    String message,
  ) {
    return showSnackBar(message, backgroundColor: colors.error);
  }
}
