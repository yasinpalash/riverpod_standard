import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/constants/storage_keys.dart';

import '../../support/fakes.dart';
import 'package:riverpod_standard/shared/providers/storage_providers.dart';
import 'package:riverpod_standard/shared/providers/theme_provider.dart';

void main() {
  ProviderContainer containerWith(FakeLocalStorage storage) {
    final container = ProviderContainer(
      overrides: [storageServiceProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    container.listen(appThemeProvider, (_, _) {});
    return container;
  }

  test('restores the saved theme', () async {
    final storage =
        FakeLocalStorage()..values[StorageKeys.currentTheme] = 'dark';
    final container = containerWith(storage);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(appThemeProvider), ThemeMode.dark);
  });

  test('a corrupt saved value falls back to light', () async {
    final storage =
        FakeLocalStorage()..values[StorageKeys.currentTheme] = 'banana';
    final container = containerWith(storage);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(appThemeProvider), ThemeMode.light);
  });

  test('toggle persists and survives a provider rebuild', () async {
    final storage = FakeLocalStorage();
    final container = containerWith(storage);
    container.read(appThemeProvider.notifier).toggleTheme();
    expect(container.read(appThemeProvider), ThemeMode.dark);
    expect(storage.values[StorageKeys.currentTheme], 'dark');

    container.invalidate(appThemeProvider); // build() runs a second time
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(appThemeProvider), ThemeMode.dark);
  });
}
