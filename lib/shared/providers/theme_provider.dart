import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/constants/storage_keys.dart';
import 'package:neos_finance/core/storage/local_storage_service.dart';
import 'package:neos_finance/shared/providers/storage_providers.dart';

final appThemeProvider = NotifierProvider<AppThemeModeNotifier, ThemeMode>(
  AppThemeModeNotifier.new,
);

class AppThemeModeNotifier extends Notifier<ThemeMode> {
  LocalStorageService get _storage => ref.read(storageServiceProvider);

  /// Storage reads are synchronous, so the saved mode is known on the first
  /// frame (no light-to-dark flash). Unknown or corrupt values fall back to
  /// light.
  @override
  ThemeMode build() {
    final saved = _storage.getString(StorageKeys.currentTheme);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.light;
  }

  void toggleTheme() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _storage.setString(StorageKeys.currentTheme, state.name);
  }
}
