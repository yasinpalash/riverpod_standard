import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/app_theme.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/theme/custom_themes/button_themes.dart';

/// Values the JSON does not list, measured from the component board (page 13,
/// vector) and the screen PNGs of docs/Mobile-Handoff-ui.pdf.
void main() {
  final t = AppTheme.lightTheme;
  final s = t.colorScheme;
  final c = t.extension<AppColorsExtension>()!;
  const strong = Color(0xFFCBD5E1);

  test('fields: 48 high, radius 14, #CBD5E1 border, 2 px focus/error', () {
    final d = t.inputDecorationTheme;
    OutlineInputBorder b(InputBorder? x) => x! as OutlineInputBorder;
    expect(b(d.enabledBorder).borderSide.color, strong);
    expect(b(d.enabledBorder).borderRadius, BorderRadius.circular(14));
    expect(
      b(d.focusedBorder).borderSide,
      BorderSide(color: s.primary, width: 2),
    );
    expect(b(d.errorBorder).borderSide, BorderSide(color: s.error, width: 2));
    expect(b(d.disabledBorder).borderSide.color, const Color(0xFFE2E8F0));
    final pad = d.contentPadding!.resolve(TextDirection.ltr);
    expect(
      pad.vertical +
          AppTextStyles.bodyMedium.fontSize! * AppTextStyles.bodyMedium.height!,
      48,
    );
  });

  test('secondary button: border #CBD5E1; pressed #EEF2F7 / #94A3B8', () {
    final st = t.outlinedButtonTheme.style!;
    expect(st.side!.resolve({})!.color, strong);
    expect(
      st.side!.resolve({WidgetState.pressed})!.color,
      const Color(0xFF94A3B8),
    );
    expect(
      st.backgroundColor!.resolve({WidgetState.pressed}),
      const Color(0xFFEEF2F7),
    );
    expect(st.side!.resolve({WidgetState.disabled})!.color, c.divider);
  });

  test('destructive button: pink outline, fills red when pressed', () {
    final st = AppButtonStyles.destructive(s, c);
    expect(st.side!.resolve({})!.color, const Color(0xFFFECDD5));
    expect(st.backgroundColor!.resolve({WidgetState.pressed}), s.error);
    expect(st.foregroundColor!.resolve({WidgetState.pressed}), s.onError);
  });

  test('primary disabled: #CBD5E1 with text-2 label', () {
    final st = t.elevatedButtonTheme.style!;
    expect(st.backgroundColor!.resolve({WidgetState.disabled}), strong);
    expect(
      st.foregroundColor!.resolve({WidgetState.disabled}),
      const Color(0xFF526073),
    );
  });

  test('cards: radius 20 with a 1 px #EDF1F6 border', () {
    final shape = t.cardTheme.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(AppRadius.card));
    expect(shape.side.color, const Color(0xFFEDF1F6));
  });

  test('app bar: white with a divider underneath', () {
    final shape = t.appBarTheme.shape! as Border;
    expect(shape.bottom.color, const Color(0xFFEDF1F6));
    expect(t.appBarTheme.backgroundColor, const Color(0xFFFFFFFF));
  });

  test('filter chip: #CBD5E1 outline; selected = tint, blue border', () {
    final side = t.chipTheme.side! as WidgetStateBorderSide;
    expect(side.resolve({})!.color, strong);
    expect(side.resolve({WidgetState.selected})!.color, s.primary);
    expect(t.chipTheme.selectedColor, const Color(0xFFEFF6FF));
  });

  test('badges: radius 6; grey badges use #EEF2F7 / #3A4558', () {
    expect(AppRadius.badge, 6);
    expect(c.neutralContainer, const Color(0xFFEEF2F7));
    expect(c.onNeutralContainer, const Color(0xFF3A4558));
    expect(c.endedContainer, const Color(0xFFE2E8F0));
    expect(c.onInfoContainer, const Color(0xFF1D4ED8));
  });

  test('bottom sheet handle is #CBD5E1', () {
    expect(t.bottomSheetTheme.dragHandleColor, strong);
  });

  test('navigation: 11 px labels, no indicator pill, Lucide icons', () {
    expect(AppTextStyles.navLabel.fontSize, 11);
    expect(t.navigationBarTheme.indicatorColor, Colors.transparent);
    expect(AppIcons.home.fontFamily, 'Lucide');
  });

  test('page title (Sign in) is 28 / 34 / 700', () {
    final st = t.textTheme.headlineLarge!;
    expect(st.fontSize, 28);
    expect(st.height! * st.fontSize!, closeTo(34, 1e-9));
    expect(st.fontWeight, FontWeight.w700);
  });
}
