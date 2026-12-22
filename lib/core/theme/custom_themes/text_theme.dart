import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';

/// Text themes colored from the active [ColorScheme]: `ink` for text, `text2`
/// for secondary text (slate, never pure black).
class TextThemes {
  TextThemes._();

  static TextTheme forScheme(ColorScheme s) {
    final base = AppTextStyles.textTheme;
    return base.apply(
      bodyColor: s.onSurface,
      displayColor: s.onSurface,
      decorationColor: s.onSurface,
    );
  }
}
