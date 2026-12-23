import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/errors/failures.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/utils/utils.dart';
import 'package:neos_finance/core/widgets/adaptive_scaffold.dart';
import 'package:neos_finance/core/widgets/app_error_view.dart';
import 'package:neos_finance/core/widgets/hero_summary_card.dart';
import 'package:neos_finance/core/widgets/skeleton.dart';
import 'package:neos_finance/features/approvals/presentation/providers/inbox_provider.dart';
import 'package:neos_finance/features/home/domain/entities/home_overview.dart';
import 'package:neos_finance/features/home/presentation/providers/home_overview_provider.dart';
import 'package:neos_finance/features/home/presentation/providers/home_tab_provider.dart';
import 'package:neos_finance/features/home/presentation/widgets/home_overview_sections.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

/// H01 Home, measured from the handoff:
///
/// ```text
/// ┌──────────────────────────────────────┐ header 68: company 17/700,
/// │ [Company name]                    🔔 │ "All operating units" 13 muted,
/// │ All operating units                  │ bell with a red dot, divider
/// ├──────────────────────────────────────┤
/// │ ┌ hero: waiting for your decision ─┐ │ body: hero edge to edge, rest 16 sides
/// │ Pending by type                      │ 15/700 titles, 16 above, 12 below
/// │ [5 Bills] [3 Requisitions] [2 PO]    │ 3 tiles a row, 10 apart
/// │ ┌ (2) Returned to you            › ┐ │ purple card → My docs
/// │ ┌ Your recent decisions ───────────┐ │ last decisions + badge
/// │ Quick lookups                        │ 3 tiles → Lookup
/// └──────────────────────────────────────┘
/// ```
///
/// Banner and type tiles open the inbox; the returned card opens My docs.
/// Screens not built yet (N01 notifications, document detail) are not
/// linked.
class HomeOverviewScreen extends ConsumerWidget {
  const HomeOverviewScreen({super.key});

  /// Sky wash under the header (#EAF4FC at the top on H01).
  static const double _wash = 0.06;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.colors;
    final overview = ref.watch(homeOverviewProvider);
    final data = overview.asData?.value;

    void open(HomeTab tab) {
      unawaited(ref.read(microInteractionServiceProvider).buttonTap());
      ref.read(homeTabProvider.notifier).select(tab);
    }

    Future<void> refresh() => ref.refresh(homeOverviewProvider.future);

    final Widget body;
    if (data != null) {
      body = _Overview(
        overview: data,
        onOpenInbox: (type) {
          // A tile opens its type, the banner everything (H01 navigation).
          ref.read(inboxQueryProvider.notifier)
            ..reset()
            ..showType(type);
          open(HomeTab.inbox);
        },
        onOpenMyDocs: () => open(HomeTab.myDocs),
        onOpenLookup: () => open(HomeTab.lookup),
      );
    } else if (overview.hasError) {
      final error = overview.error;
      body = AppErrorView(
        title: context.l10n.somethingWentWrong,
        message:
            error is Failure
                ? context.l10n.failureMessage(error)
                : context.l10n.somethingWentWrong,
        retryLabel: context.l10n.retry,
        onRetry: () => ref.invalidate(homeOverviewProvider),
      );
    } else {
      body = const _OverviewSkeleton();
    }

    return AdaptiveScaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: const Alignment(0, -0.65),
            colors: [s.primary.withValues(alpha: _wash), s.surface],
          ),
        ),
        child: Column(
          children: [
            HomeHeader(
              companyName: data?.companyName,
              scope: context.l10n.homeAllUnits,
              hasUnread: data?.hasUnreadNotifications ?? false,
              onNotifications:
                  () => context.showSnackBar(context.l10n.comingSoonMessage),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: refresh,
                child: ContentConstraint(
                  maxWidth: AppLayout.formMaxWidth,
                  child: body,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({
    required this.overview,
    required this.onOpenInbox,
    required this.onOpenMyDocs,
    required this.onOpenLookup,
  });

  final HomeOverview overview;

  /// With a type code to filter by, or null for all.
  final ValueChanged<String?> onOpenInbox;
  final VoidCallback onOpenMyDocs;
  final VoidCallback onOpenLookup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = overview.pendingTotal;
    final oldest = overview.oldestPending;
    final returned = overview.returned;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        // Edge-to-edge under the header; the sections keep 16 at the sides.
        HeroSummaryCard(
          fullBleed: true,
          label:
              total == 0 ? l10n.homeAllCaughtUp : l10n.homeWaitingForDecision,
          value: total,
          caption:
              total > 0 && oldest != null
                  ? l10n.homeOldest(oldest.ageDays, oldest.documentNo)
                  : null,
          actionLabel: l10n.homeOpenInbox,
          onAction: () => onOpenInbox(null),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeSectionTitle(l10n.homePendingByType),
              const SizedBox(height: AppSpacing.compact),
              HomeTileGrid(
                children: [
                  for (final type in overview.pendingByType)
                    CountTile(
                      count: type.count,
                      label: type.label,
                      onTap:
                          type.count > 0 ? () => onOpenInbox(type.code) : null,
                    ),
                ],
              ),
              if (returned != null && returned.count > 0) ...[
                const SizedBox(height: AppSpacing.relaxed),
                ReturnedCard(
                  count: returned.count,
                  title: l10n.homeReturnedTitle,
                  message: l10n.homeReturnedMessage(
                    returned.count - 1,
                    returned.firstDocumentNo,
                  ),
                  onTap: onOpenMyDocs,
                ),
              ],
              const SizedBox(height: AppSpacing.relaxed),
              RecentDecisionsCard(
                title: l10n.homeRecentDecisions,
                emptyMessage: l10n.homeNoDecisions,
                decisions: overview.recentDecisions,
              ),
              if (overview.quickLookupsEnabled) ...[
                const SizedBox(height: AppSpacing.md),
                HomeSectionTitle(l10n.homeQuickLookups),
                const SizedBox(height: AppSpacing.compact),
                HomeTileGrid(
                  children: [
                    LookupTile(
                      icon: AppIcons.accountBalance,
                      label: l10n.lookupAccountBalance,
                      onTap: onOpenLookup,
                    ),
                    LookupTile(
                      icon: AppIcons.stockOnHand,
                      label: l10n.lookupStockOnHand,
                      onTap: onOpenLookup,
                    ),
                    LookupTile(
                      icon: AppIcons.supplierDue,
                      label: l10n.lookupSupplierDue,
                      onTap: onOpenLookup,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Same shape as [_Overview] while the first load runs.
class _OverviewSkeleton extends StatelessWidget {
  const _OverviewSkeleton();

  @override
  Widget build(BuildContext context) {
    const tile = SkeletonBox(
      height: AppSpacing.xxl + AppSpacing.lg,
      radius: AppRadius.tile,
    );
    return Skeleton(
      semanticsLabel: context.l10n.loading,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        children: const [
          SkeletonBox(height: 107, radius: 0),
          SizedBox(height: AppSpacing.md),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 120, height: AppSpacing.md),
                SizedBox(height: AppSpacing.compact),
                HomeTileGrid(children: [tile, tile, tile, tile, tile, tile]),
                SizedBox(height: AppSpacing.relaxed),
                SkeletonBox(height: 160, radius: AppRadius.card),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
