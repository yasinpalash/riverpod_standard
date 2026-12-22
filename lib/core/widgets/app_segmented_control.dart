import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// One option of an [AppSegmentedControl].
class AppSegment<T> {
  const AppSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Segmented control from the handoff (board "Pending | Returned | All",
/// P02 "Sort"): a `#EEF2F7` track (radius 14) with a white thumb (radius 10,
/// 3 px inset) that slides to the selected option in 250 ms. Labels are
/// 13 / 600: ink when selected, text-2 otherwise.
///
/// The board draws it 40 high; it is 44 here so every option meets the
/// handoff's own 44 px touch rule.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : assert(segments.length >= 2, 'Give at least two segments.');

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  static const double _inset = 3;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final c = context.appColors;
    final index = segments.indexWhere((e) => e.value == selected);
    final duration = AppMotion.of(context, AppMotion.tabChange);
    final label = AppTextStyles.labelLarge;
    // Grows with the user's text size.
    final height = MediaQuery.textScalerOf(
      context,
    ).scale(AppTouch.min).clamp(AppTouch.min, double.infinity);

    return Container(
      height: height,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth / segments.length;
          return Stack(
            children: [
              if (index >= 0)
                AnimatedPositionedDirectional(
                  duration: duration,
                  curve: AppMotion.easeStandard,
                  start: width * index,
                  top: 0,
                  bottom: 0,
                  width: width,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: s.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      boxShadow: c.cardShadow,
                    ),
                  ),
                ),
              Row(
                children: [
                  for (var i = 0; i < segments.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == index,
                        inMutuallyExclusiveGroup: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (i == index) return;
                            HapticFeedback.selectionClick();
                            onChanged(segments[i].value);
                          },
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: duration,
                              curve: AppMotion.easeStandard,
                              style: label.copyWith(
                                color:
                                    i == index
                                        ? s.onSurface
                                        : s.onSurfaceVariant,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                ),
                                child: Text(
                                  segments[i].label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
