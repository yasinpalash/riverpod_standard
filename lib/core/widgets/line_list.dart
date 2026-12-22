import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// One line of a document (GRN line, PR item, transfer item).
class LineItem {
  const LineItem({
    required this.title,
    this.subtitle,
    this.trailing,
    this.trailingSubtitle,
    this.trailingTone,
    this.onTap,
  });

  /// "Toner HP 26A", "GRN-2026-00702".
  final String title;

  /// "ITM-00518 · 10 PCS × 3,850.00 est."
  final String? subtitle;

  /// Amount or quantity: "38,500.00", "240 PCS".
  final String? trailing;

  /// Second right-hand line: "28,800.00".
  final String? trailingSubtitle;

  /// Colors [trailingSubtitle], e.g. amber when a PO rate is above the last
  /// one (P13). Null: muted.
  final Color? trailingTone;

  final VoidCallback? onTap;
}

/// Line items of detail screens, measured on P03 / P12 / P14: rows 56 high
/// (8 above and below), title 15 / 700 ink, subtitle 13 muted, figures on
/// the right in the same sizes, a 1 px divider between rows.
///
/// With [collapseAfter], only that many rows show, followed by a
/// "Show N more" link ([showMoreLabel]); tapping it expands in place (P14:
/// 3; NF-07: 20).
class LineList extends StatefulWidget {
  const LineList({
    required this.lines,
    this.collapseAfter,
    this.showMoreLabel,
    super.key,
  }) : assert(
         collapseAfter == null || showMoreLabel != null,
         'collapseAfter needs showMoreLabel',
       );

  final List<LineItem> lines;
  final int? collapseAfter;

  /// Builds the link text from the hidden count: `(n) => 'Show $n more items'`.
  final String Function(int hidden)? showMoreLabel;

  @override
  State<LineList> createState() => _LineListState();
}

class _LineListState extends State<LineList> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final limit = widget.collapseAfter;
    final hidden =
        !_expanded && limit != null && widget.lines.length > limit
            ? widget.lines.length - limit
            : 0;
    final shown = widget.lines.take(widget.lines.length - hidden).toList();
    final divider = Divider(height: 1, color: context.appColors.divider);

    return AnimatedSize(
      duration: AppMotion.of(context, AppMotion.push),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) divider,
            _Row(line: shown[i]),
          ],
          if (hidden > 0) ...[
            divider,
            _ShowMore(
              label: widget.showMoreLabel!(hidden),
              onTap: () => setState(() => _expanded = true),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.line});

  final LineItem line;

  static const _pad = EdgeInsets.symmetric(vertical: AppSpacing.sm);

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    final strong = AppTextStyles.titleSmall
        .withWeight(FontWeight.w700)
        .copyWith(color: s.onSurface);
    final small = AppTextStyles.bodySmall.copyWith(color: c.muted);

    final row = Padding(
      padding: _pad,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.title, style: strong),
                if (line.subtitle != null) Text(line.subtitle!, style: small),
              ],
            ),
          ),
          if (line.trailing != null || line.trailingSubtitle != null) ...[
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (line.trailing != null) Text(line.trailing!, style: strong),
                if (line.trailingSubtitle != null)
                  Text(
                    line.trailingSubtitle!,
                    style: small.copyWith(color: line.trailingTone),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    return MergeSemantics(
      child:
          line.onTap == null
              ? row
              : InkWell(
                onTap: line.onTap,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: row,
              ),
    );
  }
}

class _ShowMore extends StatelessWidget {
  const _ShowMore({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTouch.min),
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.titleSmall.copyWith(color: primary),
                  ),
                ),
                Icon(
                  AppIcons.chevronRight,
                  size: AppSpacing.md,
                  color: primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
