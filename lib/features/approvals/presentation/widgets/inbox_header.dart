import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox_query.dart';
import 'package:neos_finance/l10n/l10n.dart';

/// Top of P01: title with the total, filter button (blue dot while a filter
/// is on) and the type chips.
class InboxHeader extends StatelessWidget {
  const InboxHeader({
    required this.inbox,
    required this.query,
    required this.onType,
    required this.onFilter,
    super.key,
  });

  /// Null while loading: no count, no chips.
  final Inbox? inbox;
  final InboxQuery query;

  /// A type code, or null for "All".
  final ValueChanged<String?> onType;
  final VoidCallback? onFilter;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final l10n = context.l10n;
    final inbox = this.inbox;
    final title = AppTextStyles.titleLarge.copyWith(color: s.onSurface);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: s.surfaceContainerLowest.withValues(alpha: 0.85),
        border: Border(bottom: BorderSide(color: context.appColors.divider)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.md,
                end: AppSpacing.xs,
                top: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text.rich(
                        TextSpan(
                          text: l10n.inbox,
                          children: [
                            if (inbox != null)
                              TextSpan(
                                text: ' ${inbox.items.length}',
                                style: title
                                    .withWeight(FontWeight.w400)
                                    .copyWith(color: s.onSurfaceVariant),
                              ),
                          ],
                        ),
                        style: title,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onFilter,
                    tooltip:
                        query.isDefault
                            ? l10n.inboxFilter
                            : l10n.inboxFilterActive,
                    icon: Badge(
                      isLabelVisible: !query.isDefault,
                      smallSize: AppSpacing.sm,
                      backgroundColor: s.primary,
                      child: Icon(AppIcons.filter, color: s.onSurface),
                    ),
                  ),
                ],
              ),
            ),
            if (inbox != null) _chips(context, inbox),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  Widget _chips(BuildContext context, Inbox inbox) {
    final counts = inbox.countsByType(query);
    final total = counts.values.fold(0, (a, b) => a + b);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          _TypeChip(
            label: '${context.l10n.inboxAll} $total',
            selected: query.types.isEmpty,
            onTap: () => onType(null),
          ),
          // Types with nothing waiting stay out, unless picked in the filter.
          for (final t in inbox.types)
            if ((counts[t.code] ?? 0) > 0 || query.types.contains(t.code))
              _TypeChip(
                label: '${t.shortLabel} ${counts[t.code] ?? 0}',
                selected: query.types.contains(t.code),
                onTap: () => onType(t.code),
              ),
        ],
      ),
    );
  }
}

/// 38 px pill in a 44 px touch area; selected = brand gradient, white label.
class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTouch.min),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: s.surfaceContainerLowest,
                gradient: selected ? c.primaryGradient : null,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: selected ? null : Border.all(color: c.divider),
                boxShadow: c.cardShadow,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.compact,
                  vertical: AppSpacing.sm + AppSpacing.xs / 2,
                ),
                child: Text(
                  label,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: selected ? s.onPrimary : s.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
