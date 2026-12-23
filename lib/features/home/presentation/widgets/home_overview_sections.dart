import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';
import 'package:neos_finance/core/widgets/status_badge.dart';
import 'package:neos_finance/features/home/domain/entities/home_overview.dart';
import 'package:neos_finance/l10n/l10n.dart';

/// Pieces of H01 Home; sizes measured from the handoff.

/// Header bar: company name 17 / 700, scope 12 muted, bell with a red dot
/// for unread notifications, white over the wash, 1 px divider below.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.companyName,
    required this.scope,
    required this.hasUnread,
    required this.onNotifications,
    super.key,
  });

  /// Null while loading.
  final String? companyName;
  final String scope;
  final bool hasUnread;
  final VoidCallback onNotifications;

  /// Header height under the status bar, 1 px divider included.
  static const double height = 69;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: s.surfaceContainerLowest.withValues(alpha: 0.85),
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: SafeArea(
        bottom: false,
        // Grows with large text instead of clipping it.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              end: AppSpacing.xs,
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          companyName ?? '',
                          style: AppTextStyles.titleMedium
                              .withWeight(FontWeight.w700)
                              .copyWith(color: s.onSurface),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          scope,
                          style: AppTextStyles.labelSmall
                              .withWeight(FontWeight.w400)
                              .copyWith(color: c.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onNotifications,
                  tooltip:
                      hasUnread ? l10n.notificationsUnread : l10n.notifications,
                  icon: Badge(
                    isLabelVisible: hasUnread,
                    smallSize: AppSpacing.sm + AppSpacing.xs / 2,
                    backgroundColor: s.error,
                    alignment: const AlignmentDirectional(0.9, -0.9),
                    child: Icon(AppIcons.notifications, color: s.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 15 / 700 section title ("Pending by type").
class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AppTextStyles.titleSmall
          .withWeight(FontWeight.w700)
          .copyWith(color: context.colors.onSurface),
    ),
  );
}

/// Tiles three to a row, 10 apart; tiles of a row share the tallest height
/// (a two-line "Purchase orders" stretches its neighbours).
class HomeTileGrid extends StatelessWidget {
  const HomeTileGrid({required this.children, super.key});

  final List<Widget> children;

  static const int columns = 3;

  /// Measured: 10 between tiles, both ways.
  static const double gap = AppSpacing.sm + AppSpacing.xs / 2;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (i > 0) rows.add(const SizedBox(height: gap));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = i; j < i + columns; j++) ...[
                if (j > i) const SizedBox(width: gap),
                Expanded(
                  child: j < children.length ? children[j] : const SizedBox(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

/// White tile: radius 16, 1 px divider border, tappable when [onTap] is set.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.child,
    required this.padding,
    required this.semanticsLabel,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final String semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.tile);
    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Material(
        color: context.colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: context.appColors.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// "5 / Bills": count 20 / 800 ink, type 12 text-2.
class CountTile extends StatelessWidget {
  const CountTile({
    required this.count,
    required this.label,
    this.onTap,
    super.key,
  });

  final int count;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    return _Tile(
      onTap: onTap,
      semanticsLabel: '$count $label',
      padding: _tilePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: AppTextStyles.tileCount.copyWith(
              color: s.onSurface,
              fontFeatures: AppTextStyles.tabular,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.labelSmall
                .withWeight(FontWeight.w400)
                .copyWith(color: s.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Measured: 12 at the sides, 11 above and below (tiles 81 / 65 high).
const _tilePadding = EdgeInsets.symmetric(
  horizontal: AppSpacing.compact,
  vertical: 11,
);

/// Quick lookup: 20 primary icon over a 12 / 600 centred label.
class LookupTile extends StatelessWidget {
  const LookupTile({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    return _Tile(
      onTap: onTap,
      semanticsLabel: label,
      padding: const EdgeInsets.all(AppSpacing.compact),
      child: Column(
        children: [
          Icon(icon, size: AppSpacing.relaxed, color: s.primary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSmall
                .withWeight(FontWeight.w600)
                .copyWith(color: s.onSurface),
          ),
        ],
      ),
    );
  }
}

/// "Returned to you": purple-tinted card with the count in a 36 disc, a
/// 14 / 700 title, a 12 purple line and a chevron; 66 high.
class ReturnedCard extends StatelessWidget {
  const ReturnedCard({
    required this.count,
    required this.title,
    required this.message,
    required this.onTap,
    super.key,
  });

  final int count;
  final String title;
  final String message;
  final VoidCallback onTap;

  /// Measured height (a 36 disc and 15 above and below).
  static const double _minHeight = 66;

  /// Tint and border strength over white (#F7F3FE / #DDD0FB on H01).
  static const double _fill = 0.06;
  static const double _outline = 0.25;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    final radius = BorderRadius.circular(AppRadius.card);
    return Semantics(
      button: true,
      label: '$title. $message',
      excludeSemantics: true,
      child: Material(
        color: Color.alphaBlend(
          c.returned.withValues(alpha: _fill),
          s.surfaceContainerLowest,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.returned.withValues(alpha: _outline)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: _minHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: AppSpacing.xl + AppSpacing.xs,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.returned,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$count',
                        style: AppTextStyles.titleMedium
                            .withWeight(FontWeight.w700)
                            .copyWith(color: c.onHero),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.compact),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: _rowTitle.copyWith(color: s.onSurface),
                      ),
                      Text(
                        message,
                        style: _rowSubtitle.copyWith(
                          color: c.onReturnedContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  AppIcons.chevronRight,
                  size: AppSpacing.relaxed,
                  color: c.returned,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White card: "Your recent decisions" then one row per decision
/// (document number, "Bill · today 10:12", status badge).
class RecentDecisionsCard extends StatelessWidget {
  const RecentDecisionsCard({
    required this.title,
    required this.emptyMessage,
    required this.decisions,
    this.now,
    super.key,
  });

  final String title;
  final String emptyMessage;
  final List<RecentDecision> decisions;

  /// Reference time for "today" / "yesterday"; defaults to the clock.
  final DateTime? now;

  String _when(BuildContext context, DateTime at) {
    final l10n = context.l10n;
    final ref = now ?? DateTime.now();
    final day = DateUtils.dateOnly(at);
    final today = DateUtils.dateOnly(ref);
    if (day == today) {
      final time = MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(at),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
      return l10n.decidedToday(time);
    }
    if (today.difference(day).inDays == 1) return l10n.decidedYesterday;
    return DateFormat.MMMd(
      Localizations.localeOf(context).toString(),
    ).format(at);
  }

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
        // Rows carry their own 10 above and below.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.compact,
          AppSpacing.md,
          AppSpacing.xs / 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            HomeSectionTitle(title),
            const SizedBox(height: _rowGap),
            if (decisions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: _rowGap),
                child: Text(
                  emptyMessage,
                  style: _rowSubtitle.copyWith(color: c.muted),
                ),
              )
            else
              for (var i = 0; i < decisions.length; i++) ...[
                if (i > 0) Divider(height: 1, color: c.divider),
                _DecisionRow(
                  decision: decisions[i],
                  when: _when(context, decisions[i].decidedAt),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

/// Measured: 10 above and below each decision row (56 high).
const double _rowGap = AppSpacing.sm + AppSpacing.xs / 2;

/// Row text on Home cards: 14 / 700 title over a 12 line.
final TextStyle _rowTitle = AppTextStyles.buttonCompact.withWeight(
  FontWeight.w700,
);
final TextStyle _rowSubtitle = AppTextStyles.labelSmall.withWeight(
  FontWeight.w400,
);

class _DecisionRow extends StatelessWidget {
  const _DecisionRow({required this.decision, required this.when});

  final RecentDecision decision;
  final String when;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _rowGap),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    decision.documentNo,
                    style: _rowTitle.copyWith(color: s.onSurface),
                  ),
                  Text(
                    '${decision.typeLabel} · $when',
                    style: _rowSubtitle.copyWith(
                      color: context.appColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            StatusBadge.fromStatus(decision.status),
          ],
        ),
      ),
    );
  }
}
