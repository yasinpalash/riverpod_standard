import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_palette.dart';

/// Brand colors of the app icon and splash (handoff "App icon & splash",
/// A00). They are the same in light and dark mode, so they live here and not
/// in `AppColorsExtension`.
abstract final class AppBrand {
  /// Icon tile: blue → navy at 135°.
  static const Color tileStart = AppColors.accent; // #3B82F6
  static const Color tileEnd = AppColors.heroEnd; // #1E40AF

  /// The check badge on the document.
  static const Color badge = AppColors.heroStart; // #0F2744

  /// The document, the check and the splash title.
  static const Color white = Color(0xFFFFFFFF);

  /// The two text lines on the document.
  static const Color docLines = Color(0xFF93C5FD);

  /// Splash (A00) background, top → bottom, with a soft glow top right.
  static const Color splashTop = AppColors.heroStart;
  static const Color splashBottom = AppColors.heroEnd;
  static const Color splashGlow = AppColors.accent;

  /// Splash text: tagline and footer.
  static const Color splashTagline = Color(0xFFBFDBFE);
  static const Color splashFooter = docLines;
}
