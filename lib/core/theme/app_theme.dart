import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/constants/app_colors.dart';
import 'package:riverpod_standard/core/constants/storage_keys.dart';
import 'package:riverpod_standard/core/storage/local_storage_service.dart';
import 'package:riverpod_standard/core/theme/custom_themes/app_bar_theme.dart';
import 'package:riverpod_standard/core/theme/custom_themes/app_text_styles.dart';
import 'package:riverpod_standard/core/theme/custom_themes/elevated_button_theme.dart';
import 'package:riverpod_standard/core/theme/custom_themes/text_field_theme.dart';
import 'package:riverpod_standard/core/theme/custom_themes/text_theme.dart';
import 'package:riverpod_standard/shared/providers/app_provider.dart';

final appThemeProvider = NotifierProvider<AppThemeModeNotifier, ThemeMode>(
  AppThemeModeNotifier.new,
);

class AppThemeModeNotifier extends Notifier<ThemeMode> {
  // A getter, not a `late final` field: build() can run again and a second
  // assignment to a late final throws.
  LocalStorageService get _storage => ref.read(storageServiceProvider);

  @override
  ThemeMode build() {
    Future.microtask(getCurrentTheme);
    return ThemeMode.light;
  }

  void toggleTheme() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    unawaited(_storage.set(StorageKeys.currentTheme, state.name));
  }

  Future<void> getCurrentTheme() async {
    final saved = await _storage.get(StorageKeys.currentTheme);
    // Unknown or corrupt stored value falls back to light.
    state = ThemeMode.values.asNameMap()['$saved'] ?? ThemeMode.light;
  }
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.lightGrey,
        error: AppColors.error,
        surface: AppColors.black,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.white,
        onError: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.black,
      textTheme: TextThemes.darkTextTheme,
      primaryTextTheme: TextThemes.primaryTextTheme,
      appBarTheme: AppBarForTheme.darkAppBarTheme,
      elevatedButtonTheme: AppElevatedButtonTheme.darkElevatedButtonTheme,
      inputDecorationTheme: AppTextFormFieldTheme.darkInputDecorationTheme,
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.lightGrey,
        error: AppColors.error,
        surface: AppColors.white,
        onPrimary: AppColors.white,
        onSecondary: AppColors.black,
        onSurface: AppColors.black,
        onError: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.white,
      textTheme: TextThemes.lightTextTheme,
      primaryTextTheme: TextThemes.primaryTextTheme,
      appBarTheme: AppBarForTheme.lightAppBarTheme,
      elevatedButtonTheme: AppElevatedButtonTheme.lightElevatedButtonTheme,
      inputDecorationTheme: AppTextFormFieldTheme.lightInputDecorationTheme,
    );
  }
}
