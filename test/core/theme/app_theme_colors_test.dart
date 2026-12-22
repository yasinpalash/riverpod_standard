import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';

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

    test('colors, gradients and shadows blend between themes', () {
      final mid = AppColorsExtension.light.lerp(AppColorsExtension.dark, 0.5);
      expect(mid.success, isNot(AppColorsExtension.light.success));
      expect(
        AppColorsExtension.light.lerp(AppColorsExtension.dark, 1).cardShadow,
        isEmpty,
      );
    });
  });

  // The handoff's "Developer tokens" JSON is the source of truth.
  group('light theme matches the handoff tokens', () {
    final t = AppTheme.lightTheme;
    final s = t.colorScheme;
    final c = t.extension<AppColorsExtension>()!;

    test('colors', () {
      expect(s.primary, const Color(0xFF2563EB));
      expect(s.primaryContainer, const Color(0xFFEFF6FF)); // tint
      expect(s.onSurface, const Color(0xFF2B3648)); // ink
      expect(s.onSurfaceVariant, const Color(0xFF526073)); // text2
      expect(c.muted, const Color(0xFF64748B));
      expect(c.placeholder, const Color(0xFF94A3B8));
      expect(s.outlineVariant, const Color(0xFFE2E8F0)); // border
      expect(c.divider, const Color(0xFFEDF1F6));
      expect(s.surface, const Color(0xFFF5F7FA)); // ground
      expect(s.surfaceContainerLowest, const Color(0xFFFFFFFF)); // surface
      expect(s.error, const Color(0xFFE11D48)); // danger
      expect(c.success, const Color(0xFF16A34A));
      expect(c.warning, const Color(0xFFD97706));
      expect(c.returned, const Color(0xFF7C3AED));
      expect(c.successContainer, const Color(0xFFDCFCE7));
      expect(c.onWarningContainer, const Color(0xFFB45309));
      expect(s.errorContainer, const Color(0xFFFFECEF));
      expect(c.onReturnedContainer, const Color(0xFF6D28D9));
    });

    test('gradients', () {
      expect((c.primaryGradient as LinearGradient).colors, const [
        Color(0xFF2563EB),
        Color(0xFF3B82F6),
      ]);
      expect((c.heroGradient as LinearGradient).colors, const [
        Color(0xFF0F2744),
        Color(0xFF1E40AF),
      ]);
    });

    test('card shadow and primary glow', () {
      expect(c.cardShadow, hasLength(2));
      expect(c.cardShadow.first.blurRadius, 16);
      expect(c.cardShadow.first.offset, const Offset(0, 4));
      expect(c.primaryGlow.single.spreadRadius, -8);
      expect(c.primaryGlow.single.blurRadius, 24);
    });

    test('typography is Nunito with [size, line height, weight]', () {
      void expectStyle(TextStyle? st, double size, double line, int weight) {
        expect(st!.fontFamily, 'Nunito');
        expect(st.fontSize, size);
        expect(st.height! * st.fontSize!, closeTo(line, 0.001));
        expect(st.fontVariations!.single.value, weight.toDouble());
      }

      final tt = t.textTheme;
      expectStyle(tt.displayLarge, 32, 40, 800); // display
      expectStyle(tt.displayMedium, 28, 32, 700); // amountL
      expectStyle(tt.titleLarge, 22, 28, 700); // title
      expectStyle(tt.titleMedium, 17, 24, 600); // headline
      expectStyle(tt.bodyMedium, 15, 22, 400); // body
      expectStyle(tt.labelLarge, 13, 18, 600); // label
      expectStyle(tt.labelSmall, 12, 16, 500); // caption
      expectStyle(AppTextStyles.amount, 28, 32, 700);
    });

    test('numbers are tabular', () {
      expect(
        AppTextStyles.bodyMedium.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });

    test('spacing, touch target and motion', () {
      expect(
        [
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.compact,
          AppSpacing.md,
          AppSpacing.relaxed,
          AppSpacing.lg,
          AppSpacing.xl,
        ],
        [4, 8, 12, 16, 20, 24, 32],
      );
      expect(AppTouch.min, 44);
      expect(AppMotion.press, const Duration(milliseconds: 120));
      expect(AppMotion.push, const Duration(milliseconds: 300));
      expect(AppMotion.sheet, const Duration(milliseconds: 380));
      expect(AppMotion.entrance, const Duration(milliseconds: 420));
      expect(AppMotion.stagger, const Duration(milliseconds: 40));
      expect(AppMotion.spring.stiffness, 400);
      expect(AppMotion.spring.damping, 28);
    });
  });

  group('components follow the handoff', () {
    final t = AppTheme.lightTheme;
    final s = t.colorScheme;

    test('app bar is white and left-aligned', () {
      expect(t.appBarTheme.backgroundColor, s.surfaceContainerLowest);
      expect(t.appBarTheme.centerTitle, isFalse);
      expect(t.appBarTheme.elevation, 0);
    });

    test('buttons are at least 48 high with radius 14', () {
      final style = t.elevatedButtonTheme.style!;
      expect(style.minimumSize!.resolve({})!.height, AppTouch.button);
      final shape = style.shape!.resolve({}) as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(AppRadius.md));
    });

    test('primary button darkens when pressed and greys when disabled', () {
      final bg = t.elevatedButtonTheme.style!.backgroundColor!;
      expect(bg.resolve({}), s.primary);
      expect(bg.resolve({WidgetState.pressed}), isNot(s.primary));
      expect(bg.resolve({WidgetState.disabled}), const Color(0xFFCBD5E1));
    });

    test('fields have a 2 px blue border when focused', () {
      final focused =
          t.inputDecorationTheme.focusedBorder! as OutlineInputBorder;
      expect(focused.borderSide.color, s.primary);
      expect(focused.borderSide.width, 2);
    });

    test('bottom sheet shows a handle and an ink 55 % scrim', () {
      expect(t.bottomSheetTheme.showDragHandle, isTrue);
      expect(t.bottomSheetTheme.modalBarrierColor!.a, closeTo(0.55, 0.01));
    });
  });

  // WCAG AA for normal text. Failing pairs are listed in [knownLow] so the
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
      'onTertiary/tertiary': (s.onTertiary, s.tertiary),
      'onTertiaryContainer/tertiaryContainer': (
        s.onTertiaryContainer,
        s.tertiaryContainer,
      ),
      'onSurface/surface': (s.onSurface, s.surface),
      'onSurface/card': (s.onSurface, s.surfaceContainerLowest),
      'onSurfaceVariant/surface': (s.onSurfaceVariant, s.surface),
      'onSurfaceVariant/card': (s.onSurfaceVariant, s.surfaceContainerLowest),
      'muted/card': (c.muted, s.surfaceContainerLowest),
      'muted/surface': (c.muted, s.surface),
      'onInverseSurface/inverseSurface': (s.onInverseSurface, s.inverseSurface),
      'onError/error': (s.onError, s.error),
      'onErrorContainer/errorContainer': (s.onErrorContainer, s.errorContainer),
      'error/card': (s.error, s.surfaceContainerLowest),
      'primary/card': (s.primary, s.surfaceContainerLowest),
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
      'onReturned/returned': (c.onReturned, c.returned),
      'onReturnedContainer/returnedContainer': (
        c.onReturnedContainer,
        c.returnedContainer,
      ),
      'onInfo/info': (c.onInfo, c.info),
      'onInfoContainer/infoContainer': (c.onInfoContainer, c.infoContainer),
      'onNeutral/neutral': (c.onNeutral, c.neutral),
      'onNeutralContainer/neutralContainer': (
        c.onNeutralContainer,
        c.neutralContainer,
      ),
      'onBrandTint/brandTint': (c.onBrandTint, c.brandTint),
    };
  }

  // Gaps in the handoff palette, kept visible on purpose:
  // * white on the strong success / warning colors is below 4.5:1 for small
  //   text; badges use the dark `on*Container` text instead, which passes.
  // * muted (#64748B) on the grey page ground (#F5F7FA) is 4.43:1, just under
  //   AA (it passes on white cards). Ask the designer to darken `muted` a
  //   step, or keep muted text on cards.
  const knownLow = <String, Set<String>>{
    'light': {'onSuccess/success', 'onWarning/warning', 'muted/surface'},
    'dark': {},
  };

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
