import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// Document card of the approval inbox (P01) and document lists (M01),
/// measured from the handoff:
///
/// ```text
/// ┌──────────────────────────────────────────────┐  white, radius 20,
/// │ BILL · 4 days                     [L2 of 3]  │  1 px #EDF1F6 border,
/// │ BR-2026-00921          BDT 3,46,200.00       │  soft card shadow,
/// │ Nusrat K. · submitted 13 Dec                 │  92 high
/// └──────────────────────────────────────────────┘
/// ```
///
/// * [overline]: document type + age, 12 / 500, text-2 (type in capitals)
/// * [docNo] and [amount]: 15 / 700, ink, tabular figures
/// * [trailing]: right-hand text when there is no amount ("14 lines")
/// * [subtitle]: 13 / 400, text-2; [footnote]: 12, muted
/// * [badge]: usually a small `StatusBadge`
///
/// Without [overline] the number takes the first row next to the badge (the
/// board's "Document card · list row" variant). Pressing scales the card to
/// 0.98 (120 ms); [entranceIndex] plays the list entrance: fade + 12 px rise,
/// 40 ms stagger, first 6 cards only, once.
class DocCard extends StatefulWidget {
  const DocCard({
    required this.docNo,
    this.overline,
    this.badge,
    this.amount,
    this.trailing,
    this.subtitle,
    this.footnote,
    this.onTap,
    this.entranceIndex,
    super.key,
  });

  final String docNo;
  final String? overline;
  final Widget? badge;
  final String? amount;
  final String? trailing;
  final String? subtitle;
  final String? footnote;
  final VoidCallback? onTap;
  final int? entranceIndex;

  @override
  State<DocCard> createState() => _DocCardState();
}

class _DocCardState extends State<DocCard> with SingleTickerProviderStateMixin {
  static const double _borderWidth = 1;

  /// Above this the number and the amount may no longer fit side by side.
  static const double _largeTextScale = 1.3;

  bool _pressed = false;
  AnimationController? _entrance;
  Animation<double>? _entranceCurve;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final i = widget.entranceIndex;
    if (_entrance != null || i == null) return;
    if (i >= AppMotion.staggerLimit || AppMotion.reduceMotion(context)) return;
    // The stagger delay is the start of the interval: no timers.
    final delay = AppMotion.staggerDelay(i);
    final total = delay + AppMotion.entrance;
    final controller = AnimationController(vsync: this, duration: total);
    _entrance = controller;
    _entranceCurve = CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.easeStandard,
      ),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _entrance?.dispose();
    super.dispose();
  }

  void _setPressed(bool v) {
    if (widget.onTap != null && _pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final c = context.appColors;
    final w = widget;

    final strong = AppTextStyles.titleSmall
        .withWeight(FontWeight.w700)
        .copyWith(color: s.onSurface);
    final overlineStyle = AppTextStyles.labelSmall.copyWith(
      color: s.onSurfaceVariant,
    );
    final subtitleStyle = AppTextStyles.bodySmall.copyWith(
      color: s.onSurfaceVariant,
    );
    final trailingStyle = AppTextStyles.bodyMedium.copyWith(
      color: s.onSurfaceVariant,
    );
    final footnoteStyle = AppTextStyles.labelSmall
        .withWeight(FontWeight.w400)
        .copyWith(color: c.muted);

    Widget row(Widget left, Widget? right) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: left),
        if (right != null) ...[const SizedBox(width: AppSpacing.sm), right],
      ],
    );
    Text one(String t, TextStyle st) =>
        Text(t, style: st, maxLines: 1, overflow: TextOverflow.ellipsis);

    final right =
        w.amount != null
            ? Text(w.amount!, style: strong, maxLines: 1)
            : w.trailing != null
            ? Text(w.trailing!, style: trailingStyle, maxLines: 1)
            : null;

    final largeText =
        MediaQuery.textScalerOf(context).scale(1) > _largeTextScale;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (w.overline != null) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.relaxed),
            child: row(one(w.overline!, overlineStyle), w.badge),
          ),
          const SizedBox(height: AppSpacing.xs / 2),
          if (right == null || !largeText)
            row(one(w.docNo, strong), right)
          else
            // The amount drops under the number, never cut off.
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              spacing: AppSpacing.sm,
              children: [one(w.docNo, strong), right],
            ),
        ] else ...[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.relaxed),
            child: row(one(w.docNo, strong), w.badge),
          ),
          if (right != null) ...[
            const SizedBox(height: AppSpacing.xs / 2),
            Align(alignment: AlignmentDirectional.centerEnd, child: right),
          ],
        ],
        if (w.subtitle != null) ...[
          const SizedBox(height: AppSpacing.xs),
          one(w.subtitle!, subtitleStyle),
        ],
        if (w.footnote != null) ...[
          const SizedBox(height: AppSpacing.xs / 2),
          one(w.footnote!, footnoteStyle),
        ],
      ],
    );

    final radius = BorderRadius.circular(AppRadius.card);
    Widget card = AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: AppMotion.of(context, AppMotion.press),
      curve: AppMotion.easeStandard,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: s.surfaceContainerLowest,
          borderRadius: radius,
          border: Border.all(color: c.divider),
          boxShadow: c.cardShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: w.onTap,
            onHighlightChanged: _setPressed,
            borderRadius: radius,
            splashFactory: NoSplash.splashFactory,
            highlightColor: c.skeletonHighlight,
            child: Padding(
              // Inside the 1 px border, like the handoff (92 high on P01).
              padding:
                  const EdgeInsets.symmetric(
                    horizontal: AppSpacing.cardInset,
                    vertical: AppSpacing.compact,
                  ) +
                  const EdgeInsets.all(_borderWidth),
              child: content,
            ),
          ),
        ),
      ),
    );

    final curved = _entranceCurve;
    if (curved != null) {
      card = FadeTransition(
        opacity: curved,
        child: AnimatedBuilder(
          animation: curved,
          builder:
              (context, child) => Transform.translate(
                offset: Offset(0, (1 - curved.value) * AppSpacing.compact),
                child: child,
              ),
          child: card,
        ),
      );
    }
    return MergeSemantics(child: card);
  }
}
