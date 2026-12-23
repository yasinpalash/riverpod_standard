import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/widgets/adaptive_scaffold.dart';
import 'package:neos_finance/features/approvals/presentation/providers/inbox_tab_provider.dart';
import 'package:neos_finance/features/home/presentation/providers/home_tab_provider.dart';
import 'package:neos_finance/features/home/presentation/providers/home_overview_provider.dart';
import 'package:neos_finance/features/home/presentation/screens/home_overview_screen.dart';
import 'package:neos_finance/features/home/presentation/widgets/more_tab.dart';
import 'package:neos_finance/features/home/presentation/widgets/tab_placeholder.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

/// Signed-in shell: bottom bar on phones, rail on tablets/desktop. Each tab
/// keeps its own state (IndexedStack); back from another tab returns to Home.
class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  static const _tabs = HomeTab.values;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(homeTabProvider);
    final l10n = context.l10n;
    final pending =
        ref.watch(homeOverviewProvider).asData?.value.pendingTotal ?? 0;

    final destinations = [
      AdaptiveDestination(icon: const Icon(AppIcons.home), label: l10n.home),
      AdaptiveDestination(
        icon: const Icon(AppIcons.inbox),
        label: l10n.inbox,
        badgeCount: pending,
      ),
      AdaptiveDestination(
        icon: const Icon(AppIcons.myDocs),
        label: l10n.myDocs,
      ),
      AdaptiveDestination(
        icon: const Icon(AppIcons.lookup),
        label: l10n.lookup,
      ),
      AdaptiveDestination(icon: const Icon(AppIcons.more), label: l10n.more),
    ];

    return PopScope(
      canPop: tab == HomeTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(homeTabProvider.notifier).select(HomeTab.home);
      },
      child: AdaptiveScaffold(
        destinations: destinations,
        selectedIndex: tab.index,
        onDestinationSelected: (i) {
          unawaited(ref.read(microInteractionServiceProvider).buttonTap());
          ref.read(homeTabProvider.notifier).select(_tabs[i]);
        },
        body: IndexedStack(
          index: tab.index,
          children: [
            const HomeOverviewScreen(),
            ref.watch(inboxTabProvider),
            TabPlaceholder(title: l10n.myDocs, icon: AppIcons.myDocs),
            TabPlaceholder(title: l10n.lookup, icon: AppIcons.lookup),
            const MoreTab(),
          ],
        ),
      ),
    );
  }
}
