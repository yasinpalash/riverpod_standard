import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/widgets/offline_view.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

/// X01 rule (NF-06): offline **and** nothing cached → the full-screen
/// [OfflineView]; otherwise [child] (with the top offline banner from
/// `InternetStatusBanner`).
///
/// "We'll retry automatically": the gate listens to connectivity, so the
/// screen comes back by itself; "Try again" checks at once. [onViewCached]
/// opens the read-only cached inbox; null hides that button.
class OfflineGate extends ConsumerStatefulWidget {
  const OfflineGate({
    required this.hasCachedData,
    required this.child,
    this.onViewCached,
    super.key,
  });

  final bool hasCachedData;
  final Widget child;
  final VoidCallback? onViewCached;

  @override
  ConsumerState<OfflineGate> createState() => _OfflineGateState();
}

class _OfflineGateState extends ConsumerState<OfflineGate> {
  var _checking = false;

  Future<void> _retry() async {
    setState(() => _checking = true);
    final online = await ref.read(connectivityServiceProvider).hasConnection;
    if (!mounted) return;
    setState(() => _checking = false);
    // Online again: refresh the stream so every listener sees it now.
    if (online) ref.invalidate(connectivityStatusProvider);
  }

  @override
  Widget build(BuildContext context) {
    final offline = ref.watch(connectivityStatusProvider).value == false;
    if (!offline || widget.hasCachedData) return widget.child;

    final l10n = context.l10n;
    return OfflineView(
      title: l10n.offlineScreenTitle,
      message: l10n.offlineScreenMessage,
      retryLabel: l10n.offlineTryAgain,
      isRetrying: _checking,
      onRetry: () => unawaited(_retry()),
      viewCachedLabel: l10n.offlineViewCached,
      onViewCached: widget.onViewCached,
      footnote: l10n.offlineNothingSent,
    );
  }
}
