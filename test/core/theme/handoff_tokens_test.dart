import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';

/// Cross-checks the light theme against the "Developer tokens" JSON copied
/// from docs/Mobile-Handoff-ui.pdf (test/core/theme/handoff_tokens.json).
/// If the designer sends new tokens, replace the JSON: any drift fails here.
///
/// Where the JSON and the designed screens disagree, the screens win and the
/// difference is listed in [screenOverrides] (measured from the PNGs in the
/// PDF; see docs/DESIGN_SYSTEM.md §7).
const screenOverrides = <String, Object>{
  // Every bottom sheet (P02, P04, P05) has 20 px top corners, not 32.
  'radius.sheet': 20,
};

void main() {
  final json =
      jsonDecode(File('test/core/theme/handoff_tokens.json').readAsStringSync())
          as Map<String, dynamic>;
  final color = json['color'] as Map<String, dynamic>;
  final t = AppTheme.lightTheme;
  final s = t.colorScheme;
  final c = t.extension<AppColorsExtension>()!;

  Color hex(String key) {
    final v = color[key] as String;
    return Color(0xFF000000 | int.parse(v.substring(1), radix: 16));
  }

  test('every color token is used by the theme', () {
    final expected = <String, Color>{
      'primary': s.primary,
      'primaryPressed': c.primaryPressed,
      'accent': (c.primaryGradient as LinearGradient).colors.last,
      'tint': s.primaryContainer,
      'tintSoft': c.skeletonHighlight,
      'ink': s.onSurface,
      'text2': s.onSurfaceVariant,
      'muted': c.muted,
      'placeholder': c.placeholder,
      'border': s.outlineVariant,
      'divider': c.divider,
      'ground': s.surface,
      'surface': s.surfaceContainerLowest,
      'success': c.success,
      'successBg': c.successContainer,
      'successText': c.onSuccessContainer,
      'warning': c.warning,
      'warningBg': c.warningContainer,
      'warningText': c.onWarningContainer,
      'danger': s.error,
      'dangerBg': s.errorContainer,
      'dangerText': s.onErrorContainer,
      'returned': c.returned,
      'returnedBg': c.returnedContainer,
      'returnedText': c.onReturnedContainer,
    };
    final skipped = {'gradientPrimary', 'gradientHero', 'gradientAngle'};
    for (final key in color.keys.where((k) => !skipped.contains(k))) {
      expect(expected.containsKey(key), isTrue, reason: 'no mapping for $key');
      expect(expected[key], hex(key), reason: key);
    }
  });

  test('gradients: colors and the exact 135 degree angle', () {
    final primary = c.primaryGradient as LinearGradient;
    final hero = c.heroGradient as LinearGradient;
    expect(primary.colors, [
      for (final h in color['gradientPrimary'] as List)
        Color(0xFF000000 | int.parse((h as String).substring(1), radix: 16)),
    ]);
    expect(hero.colors, [
      for (final h in color['gradientHero'] as List)
        Color(0xFF000000 | int.parse((h as String).substring(1), radix: 16)),
    ]);
    final transform = primary.transform! as CssAngleGradientTransform;
    expect(transform.degrees, color['gradientAngle']);

    // On a square box, 135 degrees runs corner to corner.
    const box = Rect.fromLTWH(0, 0, 100, 100);
    final m = transform.transform(box)!;
    Offset map(Offset p) => MatrixUtils.transformPoint(m, p);

    expect(
      (map(const Offset(0, 50)) - const Offset(0, 0)).distance,
      lessThan(1e-6),
    );
    expect(
      (map(const Offset(100, 50)) - const Offset(100, 100)).distance,
      lessThan(1e-6),
    );
    // On a wide box the direction is still exactly 45 degrees down-right.
    const wide = Rect.fromLTWH(0, 0, 300, 100);
    final mw = transform.transform(wide)!;
    final a = MatrixUtils.transformPoint(mw, const Offset(0, 50));
    final b = MatrixUtils.transformPoint(mw, const Offset(300, 50));
    expect((b.dy - a.dy) / (b.dx - a.dx), closeTo(1, 1e-9));
  });

  test('font and tabular numbers', () {
    final font = json['font'] as Map<String, dynamic>;
    expect(AppTextStyles.fontFamily, font['family']);
    expect(font['numbers'], 'tabular-nums');
    expect(
      t.textTheme.bodyMedium!.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  test('type scale [size, line height, weight]', () {
    final type = json['type'] as Map<String, dynamic>;
    final styles = <String, TextStyle?>{
      'display': t.textTheme.displayLarge,
      'title': t.textTheme.titleLarge,
      'headline': t.textTheme.titleMedium,
      'body': t.textTheme.bodyMedium,
      'label': t.textTheme.labelLarge,
      'caption': t.textTheme.labelSmall,
      'amountL': AppTextStyles.amount,
    };
    for (final e in type.entries) {
      final [size, line, weight] = (e.value as List).cast<num>();
      final st = styles[e.key]!;
      expect(st.fontSize, size, reason: '${e.key} size');
      expect(st.height! * st.fontSize!, closeTo(line.toDouble(), 1e-9));
      expect(st.fontVariations!.single.value, weight.toDouble());
      expect(st.fontWeight!.value, weight.toInt());
    }
  });

  test('radius', () {
    final r = json['radius'] as Map<String, dynamic>;
    expect(AppRadius.sm, r['sm']);
    expect(AppRadius.md, r['md']);
    expect(AppRadius.card, r['card']);
    expect(AppRadius.sheet, screenOverrides['radius.sheet']);
    expect(r['sheet'], 32, reason: 'JSON changed: re-check the override');
    expect(AppRadius.pill, r['pill']);
  });

  test('bottom sheet and dialog use the radius tokens', () {
    final sheet = t.bottomSheetTheme.shape! as RoundedRectangleBorder;
    expect(
      sheet.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(20)),
    );
    final dialog = t.dialogTheme.shape! as RoundedRectangleBorder;
    expect(dialog.borderRadius, BorderRadius.circular(20));
  });

  test('spacing scale', () {
    expect([
      AppSpacing.xs,
      AppSpacing.sm,
      AppSpacing.compact,
      AppSpacing.md,
      AppSpacing.relaxed,
      AppSpacing.lg,
      AppSpacing.xl,
    ], (json['space'] as List).cast<num>());
  });

  // "0 4 16 rgba(30,41,59,0.06), 0 1 3 rgba(...)" -> x y blur [spread] color
  List<BoxShadow> parseShadow(String css) => [
    for (final part in RegExp(
      r'(-?\d+)\s+(-?\d+)\s+(-?\d+)(?:\s+(-?\d+))?\s+rgba\((\d+),(\d+),(\d+),([\d.]+)\)',
    ).allMatches(css))
      BoxShadow(
        offset: Offset(double.parse(part[1]!), double.parse(part[2]!)),
        blurRadius: double.parse(part[3]!),
        spreadRadius: double.parse(part[4] ?? '0'),
        color: Color.fromRGBO(
          int.parse(part[5]!),
          int.parse(part[6]!),
          int.parse(part[7]!),
          double.parse(part[8]!),
        ),
      ),
  ];

  test('shadows', () {
    final shadow = json['shadow'] as Map<String, dynamic>;
    expect(c.cardShadow, parseShadow(shadow['card'] as String));
    expect(c.primaryGlow, parseShadow(shadow['primaryGlow'] as String));
  });

  test('motion', () {
    final m = json['motion'] as Map<String, dynamic>;
    expect(AppMotion.press.inMilliseconds, m['press']);
    expect(AppMotion.push.inMilliseconds, m['push']);
    expect(AppMotion.sheet.inMilliseconds, m['sheet']);
    expect(AppMotion.entrance.inMilliseconds, m['entrance']);
    expect(AppMotion.stagger.inMilliseconds, m['stagger']);
    expect(AppMotion.spring.stiffness, (m['spring'] as Map)['stiffness']);
    expect(AppMotion.spring.damping, (m['spring'] as Map)['damping']);
    expect(AppMotion.easeStandard, const Cubic(0.2, 0.8, 0.2, 1));
    expect(m['easeStandard'], 'cubic-bezier(.2,.8,.2,1)');
  });

  test('touch target', () {
    expect(AppTouch.min, json['touchTargetMin']);
  });
}
