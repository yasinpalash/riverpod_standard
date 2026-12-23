import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// Navy hero card of the home screen (H01), measured from the handoff:
///
/// ```text
/// ┌───────────────────────────────────────────────┐ navy gradient 135°,
/// │ Waiting for your decision      ┌────────────┐ │ radius 14, blue halo,
/// │ 12                             │ Open inbox │ │ padding 16, 107 high
/// │ Oldest: 4 days · BR-2026-00921 └────────────┘ │
/// └───────────────────────────────────────────────┘
/// ```
///
/// * [label] 13 / 400, [caption] 12 / 400, white
/// * [value] 32 / 800 (JSON `display`), counts up from 0 in 600 ms on first
///   build only ("Numbers on Home"); [format] turns it into text (an amount)
/// * action: white button, 44 high, primary 14 / 600 label
///
/// The whole card is one screen-reader node ("Waiting for your decision, 12,
/// Oldest: ..."), and the button stays its own action.
class HeroSummaryCard extends StatefulWidget {
  const HeroSummaryCard({
    required this.label,
    required this.value,
    this.caption,
    this.format,
    this.actionLabel,
    this.onAction,
    this.animateValue = true,
    this.fullBleed = false,
    super.key,
  });

  final String label;
  final num value;
  final String? caption;
  final String Function(num value)? format;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool animateValue;

  /// Edge-to-edge under a header: square top corners, only the bottom rounded.
  final bool fullBleed;

  @override
  State<HeroSummaryCard> createState() => _HeroSummaryCardState();
}

class _HeroSummaryCardState extends State<HeroSummaryCard> {
  /// Rough width of the action at text scale 1 ("Open inbox" ≈ 107) and
  /// the least room the figures need beside it.
  static const double _buttonWidth = 120;
  static const double _minSummaryWidth = 140;

  bool _countUp = true;

  @override
  void didUpdateWidget(HeroSummaryCard old) {
    super.didUpdateWidget(old);
    // Only the first load counts up; later changes switch instantly.
    _countUp = false;
  }

  String _text(num v) =>
      widget.format?.call(v) ??
      (widget.value is int ? v.round().toString() : v.toString());

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final c = context.appColors;
    final on = c.onHero;
    final animate =
        widget.animateValue && _countUp && !AppMotion.reduceMotion(context);

    final value =
        animate
            ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: widget.value.toDouble()),
              duration: AppMotion.countUp,
              curve: AppMotion.easeStandard,
              builder:
                  (context, v, _) => Text(
                    _text(widget.value is int ? v.round() : v),
                    style: AppTextStyles.displayLarge.copyWith(color: on),
                  ),
            )
            : Text(
              _text(widget.value),
              style: AppTextStyles.displayLarge.copyWith(color: on),
            );

    final hasAction = widget.actionLabel != null;

    final summary = Semantics(
      container: true,
      label: [
        widget.label,
        _text(widget.value),
        if (widget.caption != null) widget.caption!,
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.label,
            style: AppTextStyles.bodySmall.copyWith(color: on),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: value,
          ),
          if (widget.caption != null)
            Text(
              widget.caption!,
              style: AppTextStyles.labelSmall
                  .withWeight(FontWeight.w400)
                  .copyWith(color: on),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );

    final button =
        hasAction
            ? FilledButton(
              onPressed: widget.onAction,
              style: FilledButton.styleFrom(
                backgroundColor: s.surfaceContainerLowest,
                foregroundColor: s.primary,
                minimumSize: const Size(AppTouch.min, AppTouch.min),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                textStyle: AppTextStyles.buttonCompact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: Text(widget.actionLabel!),
            )
            : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: c.heroGradient,
        borderRadius:
            widget.fullBleed
                ? const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.card),
                )
                : BorderRadius.circular(AppRadius.md),
        boxShadow: c.heroShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, box) {
            if (button == null) return summary;
            // Large text on a narrow card: the button goes under the
            // figures instead of squeezing them off the card.
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final stacked =
                box.maxWidth - _buttonWidth * scale < _minSummaryWidth;
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  summary,
                  const SizedBox(height: AppSpacing.compact),
                  button,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: summary),
                const SizedBox(width: AppSpacing.compact),
                button,
              ],
            );
          },
        ),
      ),
    );
  }
}
