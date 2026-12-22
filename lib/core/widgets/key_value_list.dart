import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// One row of a [KeyValueList].
class KeyValue {
  const KeyValue(this.label, this.value, {this.onTap, this.valueWidget});

  final String label;
  final String value;

  /// Makes the value a primary-colored link (phone, email, "4 ›").
  final VoidCallback? onTap;

  /// Replaces the value text (a badge, an icon + text); [value] is still read
  /// by screen readers.
  final Widget? valueWidget;
}

/// Where a [KeyValueList] sits, which sets its colors.
enum KeyValueTone {
  /// On a white card (D02): muted keys, ink values.
  surface,

  /// On the navy hero card (P03): soft white keys, bold white values.
  hero,
}

/// Label / value rows of detail screens, measured on D02 and P03: 13 px,
/// rows 26 high, key on the left, value right-aligned and wrapping under
/// itself when long. Each row is one screen-reader sentence ("Phone,
/// 01XXX-XXXXXX").
class KeyValueList extends StatelessWidget {
  const KeyValueList({
    required this.entries,
    this.tone = KeyValueTone.surface,
    super.key,
  });

  final List<KeyValue> entries;
  final KeyValueTone tone;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    final hero = tone == KeyValueTone.hero;
    final keyStyle = AppTextStyles.bodySmall.copyWith(
      color: hero ? c.onHero.withValues(alpha: 0.78) : c.muted,
    );
    final valueStyle =
        hero
            ? AppTextStyles.bodySmall
                .withWeight(FontWeight.w600)
                .copyWith(color: c.onHero)
            : AppTextStyles.bodySmall.copyWith(color: s.onSurface);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final e in entries)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                // A short key leaves its share empty: push the value right.
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(flex: 2, child: Text(e.label, style: keyStyle)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 3,
                    child: Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: _value(context, e, valueStyle, hero),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _value(BuildContext context, KeyValue e, TextStyle style, bool hero) {
    if (e.valueWidget != null) {
      return Semantics(value: e.value, child: e.valueWidget);
    }
    final text = Text(
      e.value,
      textAlign: TextAlign.end,
      style:
          e.onTap == null || hero
              ? style
              : style.copyWith(color: context.colors.primary),
    );
    if (e.onTap == null) return text;
    return Semantics(
      link: true,
      child: InkWell(
        onTap: e.onTap,
        borderRadius: BorderRadius.circular(AppRadius.badge),
        child: text,
      ),
    );
  }
}
