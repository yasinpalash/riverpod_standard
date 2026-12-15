import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/constants/app_colors.dart';
import 'package:riverpod_standard/core/theme/custom_themes/app_text_styles.dart';

class TextThemes {
  static TextTheme get baseTextTheme => AppTextStyles.textTheme;

  static TextTheme get darkTextTheme {
    return baseTextTheme.apply(
      bodyColor: AppColors.white,
      displayColor: AppColors.white,
      decorationColor: AppColors.white,
    );
  }

  static TextTheme get lightTextTheme {
    return baseTextTheme.apply(
      bodyColor: AppColors.black,
      displayColor: AppColors.black,
      decorationColor: AppColors.black,
    );
  }

  static TextTheme get primaryTextTheme {
    return baseTextTheme.apply(
      bodyColor: AppColors.primary,
      displayColor: AppColors.primary,
      decorationColor: AppColors.primary,
    );
  }
}
