import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/errors/failures.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/utils.dart';
import 'package:neos_finance/core/widgets/adaptive_scaffold.dart';
import 'package:neos_finance/core/widgets/app_error_view.dart';
import 'package:neos_finance/core/widgets/doc_card.dart';
import 'package:neos_finance/core/widgets/skeleton.dart';
import 'package:neos_finance/core/widgets/status_badge.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox_query.dart';
import 'package:neos_finance/features/approvals/presentation/providers/inbox_provider.dart';
import 'package:neos_finance/features/approvals/presentation/widgets/inbox_filter_sheet.dart';
import 'package:neos_finance/features/approvals/presentation/widgets/inbox_header.dart';
import 'package:neos_finance/l10n/l10n.dart';

/// P01 Approval inbox, measured from the handoff:
///
/// ```text
/// ┌──────────────────────────────────────┐ title 22/700 + count,
/// │ Inbox 12                          ⚟• │ filter icon, dot = filtered
/// │ (All 12) (Bills 5) (Requisitions 3)  │ type chips, scroll sideways
/// ├──────────────────────────────────────┤
/// │ Oldest first · All operating units   │ 12 muted, "Updated 09:14" right
/// │ ┌ BILL · 4 days          [L2 of 3] ┐ │ DocCard, 12 apart
/// └──────────────────────────────────────┘
/// ```
///
/// Not here yet: "Select" (P09 bulk approve, phase 3 and only when the company
/// enables it), swipe actions (P04 / P05) and the document detail (P03).
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  /// Sky wash under the header, as on Home.
  static const double _wash = 0.06;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.colors;
    final l10n = context.l10n;
    final async = ref.watch(inboxProvider);
    final query = ref.watch(inboxQueryProvider);
    final inbox = async.value;
    final notifier = ref.read(inboxQueryProvider.notifier);

    String messageOf(Object? error) =>
        error is Failure ? l10n.failureMessage(error) : l10n.somethingWentWrong;

    Future<void> refresh() async {
      try {
        ref.invalidate(inboxProvider);
        await ref.read(inboxProvider.future);
      } on Object catch (error) {
        // The last list stays on screen; say why it is not newer.
        if (context.mounted) context.showSnackBar(messageOf(error));
      }
    }

    Future<void> openFilter(Inbox inbox) async {
      final picked = await showInboxFilterSheet(
        context,
        inbox: inbox,
        query: query,
      );
      if (picked != null && context.mounted) notifier.set(picked);
    }

    final Widget body;
    if (inbox != null) {
      final items = inbox.apply(query);
      if (items.isEmpty) {
        final filtered = inbox.items.isNotEmpty;
        body = AppErrorView(
          icon: filtered ? AppIcons.filter : AppIcons.check,
          iconColor: s.primary,
          title: filtered ? l10n.inboxNoMatch : l10n.inboxEmpty,
          message: filtered ? l10n.inboxNoMatchHint : l10n.inboxEmptyHint,
          retryLabel: filtered ? l10n.inboxResetFilter : l10n.refresh,
          onRetry: filtered ? notifier.reset : () => unawaited(refresh()),
        );
      } else {
        body = RefreshIndicator(
          onRefresh: refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.compact,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            itemCount: items.length + 1,
            separatorBuilder:
                (_, i) => SizedBox(
                  height: i == 0 ? AppSpacing.sm : AppSpacing.compact,
                ),
            itemBuilder:
                (context, i) =>
                    i == 0
                        ? _ListCaption(query: query, updatedAt: inbox.fetchedAt)
                        : _InboxCard(
                          key: ValueKey(items[i - 1].id),
                          item: items[i - 1],
                          now: inbox.fetchedAt,
                          index: i - 1,
                        ),
          ),
        );
      }
    } else if (async.hasError) {
      body = AppErrorView(
        title: l10n.somethingWentWrong,
        message: messageOf(async.error),
        retryLabel: l10n.retry,
        onRetry: () => ref.invalidate(inboxProvider),
      );
    } else {
      body = Skeleton(
        semanticsLabel: l10n.loading,
        child: const SkeletonList(),
      );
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
            InboxHeader(
              inbox: inbox,
              query: query,
              onType: notifier.showType,
              onFilter:
                  inbox == null ? null : () => unawaited(openFilter(inbox)),
            ),
            Expanded(
              child: ContentConstraint(
                maxWidth: AppLayout.formMaxWidth,
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Oldest first · Dhaka Warehouse" and "Updated 09:14".
class _ListCaption extends StatelessWidget {
  const _ListCaption({required this.query, required this.updatedAt});

  final InboxQuery query;
  final DateTime updatedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTextStyles.labelSmall
        .withWeight(FontWeight.w400)
        .copyWith(color: context.colors.onSurfaceVariant);
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(updatedAt),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final sort = switch (query.sort) {
      InboxSort.oldest => l10n.inboxSortOldest,
      InboxSort.newest => l10n.inboxSortNewest,
      InboxSort.highestAmount => l10n.inboxSortAmount,
    };
    // Side by side; stacked when large text leaves no room.
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      spacing: AppSpacing.sm,
      children: [
        Text(
          '$sort · ${query.operatingUnit ?? l10n.homeAllUnits}',
          style: style,
        ),
        Text(l10n.inboxUpdated(time), style: style),
      ],
    );
  }
}

class _InboxCard extends StatelessWidget {
  const _InboxCard({
    required this.item,
    required this.now,
    required this.index,
    super.key,
  });

  final InboxItem item;
  final DateTime now;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final amount = item.amount;
    final lines = item.lineCount;
    final to = item.destinationUnit;
    final date = DateFormat(
      'd MMM',
      Localizations.localeOf(context).toString(),
    ).format(item.submittedAt);
    return DocCard(
      overline:
          '${item.typeLabel.toUpperCase()} · '
          '${l10n.inboxAge(item.ageDays(now))}',
      badge: StatusBadge(
        label: l10n.inboxLevel(item.level, item.levelCount),
        tone: StatusTone.warning,
        size: StatusBadgeSize.small,
      ),
      docNo: item.documentNo,
      amount:
          amount == null
              ? null
              : MoneyFormatter.bdtAmount(amount, currency: item.currency),
      trailing: lines == null ? null : l10n.inboxLines(lines),
      subtitle:
          to == null
              ? l10n.inboxSubmitted(item.requester, date)
              : '${item.requester} · ${item.operatingUnit} → $to',
      entranceIndex: index,
      // P03 is not built yet.
      onTap: () => context.showSnackBar(l10n.comingSoonMessage),
    );
  }
}
