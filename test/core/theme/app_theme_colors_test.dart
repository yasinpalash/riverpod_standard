import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/theme/app_colors_extension.dart';
import 'package:riverpod_standard/core/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final themes = {'light': AppTheme.lightTheme, 'dark': AppTheme.darkTheme};

  group('theme builds', () {
    for (final e in themes.entries) {
      test('${e.key} theme has scheme, text theme and semantic colors', () {
        final t = e.value;
        expect(t.colorScheme.brightness, t.brightness);
        expect(t.extension<AppColorsExtension>(), isNotNull);
        expect(t.textTheme.bodyMedium, isNotNull);
        expect(t.scaffoldBackgroundColor, t.colorScheme.surface);
      });
    }

    test('light and dark semantic palettes differ', () {
      expect(
        AppColorsExtension.light.success,
        isNot(AppColorsExtension.dark.success),
      );
    });
  });

  // WCAG AA for normal text. Failing pairs are listed in [_knownLow] so the
  // gap stays visible; remove an entry once the palette is fixed.
  const aa = 4.5;

  Map<String, (Color, Color)> pairs(ThemeData t) {
    final s = t.colorScheme;
    final c = t.extension<AppColorsExtension>()!;
    return {
      'onPrimary/primary': (s.onPrimary, s.primary),
      'onPrimaryContainer/primaryContainer': (
        s.onPrimaryContainer,
        s.primaryContainer,
      ),
      'onSecondary/secondary': (s.onSecondary, s.secondary),
      'onSurface/surface': (s.onSurface, s.surface),
      'onSurface/surfaceContainer': (s.onSurface, s.surfaceContainer),
      'onError/error': (s.onError, s.error),
      'onSuccess/success': (c.onSuccess, c.success),
      'onSuccessContainer/successContainer': (
        c.onSuccessContainer,
        c.successContainer,
      ),
      'onWarning/warning': (c.onWarning, c.warning),
      'onWarningContainer/warningContainer': (
        c.onWarningContainer,
        c.warningContainer,
      ),
      'onInfo/info': (c.onInfo, c.info),
      'onInfoContainer/infoContainer': (c.onInfoContainer, c.infoContainer),
      'onBrandTint/brandTint': (c.onBrandTint, c.brandTint),
      'onSuccessTint/successTint': (c.onSuccessTint, c.successTint),
      'onWarningTint/warningTint': (c.onWarningTint, c.warningTint),
      'onInfoTint/infoTint': (c.onInfoTint, c.infoTint),
      'onErrorTint/errorTint': (c.onErrorTint, c.errorTint),
    };
  }

  const knownLow = <String, Set<String>>{'light': {}, 'dark': {}};

  group('contrast (WCAG AA 4.5:1)', () {
    for (final e in themes.entries) {
      test('${e.key} color pairs', () {
        final low = <String>[
          for (final p in pairs(e.value).entries)
            if (!knownLow[e.key]!.contains(p.key) &&
                _contrast(p.value.$1, p.value.$2) < aa)
              '${p.key}: ${_contrast(p.value.$1, p.value.$2).toStringAsFixed(2)}',
        ];
        expect(low, isEmpty, reason: low.join('\n'));
      });
    }
  });
}
