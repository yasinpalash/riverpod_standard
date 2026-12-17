import 'package:material_ui/material_ui.dart';

/// Raw brand palette. Do NOT use directly in widgets: read colors from the
/// theme instead (`context.colors` / `context.appColors`) so light/dark work.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xff1DA1F2);
  static const Color secondary = Color(0xFFFEC601);
  static const Color accent = Color(0xFF89A7FF);

  // Neutrals
  static const Color black = Color(0xff14171A);
  static const Color white = Color(0xffffffff);
  static const Color lightGrey = Color(0xffAAB8C2);
  static const Color extraLightGrey = Color(0xffE1E8ED);

  // Dark-mode tokens (replace with the designer's dark palette)
  static const Color darkPrimary = Color(0xFF5BB8F5);
  static const Color darkOnPrimary = Color(0xFF00324F);
  static const Color darkPrimaryContainer = Color(0xFF004B72);
  static const Color darkOnPrimaryContainer = Color(0xFFCDE9FF);
  static const Color darkSurface = Color(0xFF14171A);
  static const Color darkSurfaceContainer = Color(0xFF1E2327);
  static const Color darkSurfaceContainerHigh = Color(0xFF282E33);
  static const Color darkOutline = Color(0xFF8899A6);
  static const Color darkError = Color(0xFFFF8A80);

  // Light-mode tokens
  // Brand blue fails 4.5:1 with white text, so UI uses a deeper shade.
  static const Color lightPrimary = Color(0xFF0B6FB3);
  static const Color lightPrimaryContainer = Color(0xFFCDE9FF);
  static const Color lightOnPrimaryContainer = Color(0xFF00324F);
  static const Color lightSurfaceContainer = Color(0xFFF5F8FA);
  static const Color lightSurfaceContainerHigh = extraLightGrey;
  static const Color lightOutline = Color(0xFF657786);

  // Feedback
  static const Color error = Color(0xFFD32F2F);

  static const Gradient linearGradient = LinearGradient(
    begin: Alignment(0.0, 0.0),
    end: Alignment(0.707, -0.707),
    colors: [Color(0xfffffa9e), Color(0xFFFAD0C4), Color(0xFFFAD0C4)],
  );
}
