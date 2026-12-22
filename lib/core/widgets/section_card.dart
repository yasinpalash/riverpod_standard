import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// White section card of detail screens (D02 "CONTACT", P03 "BUDGET
/// IMPACT", "GRN LINES"...): radius 20, 1 px divider border, padding 16, an
/// optional capitalised header (12 / 500, text-2, slightly spaced) with an
/// action on the right ("Edit"), and an optional muted footnote.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.child,
    this.title,
    this.action,
    this.footnote,
    super.key,
  });

  final Widget child;
  final String? title;
  final Widget? action;
  final String? footnote;

  /// Header style, also used for group labels ("ITEMS · 2", "BROWSE").
  static TextStyle headerStyle(BuildContext context) => AppTextStyles.labelSmall
      .copyWith(color: context.colors.onSurfaceVariant, letterSpacing: 0.4);

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: s.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null || action != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        (title ?? '').toUpperCase(),
                        style: headerStyle(context),
                      ),
                    ),
                  ),
                  if (action != null) action!,
                ],
              ),
              const SizedBox(height: AppSpacing.compact),
            ],
            child,
            if (footnote != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                footnote!,
                style: AppTextStyles.labelSmall
                    .withWeight(FontWeight.w400)
                    .copyWith(color: c.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
