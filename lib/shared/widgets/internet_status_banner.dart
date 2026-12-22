import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/widgets/offline_banner.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

/// Puts the [OfflineBanner] on top of every screen while the device is
/// offline (NF-06). The banner takes the status-bar inset, so the screen
/// below it lays out as if it had none, and nothing is covered.
///
/// Screens read [connectivityStatusProvider] to disable decision buttons.
class InternetStatusBanner extends ConsumerWidget {
  const InternetStatusBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(connectivityStatusProvider).value == false;
    final l10n = context.l10n;

    return Column(
      children: [
        AnimatedSize(
          duration: AppMotion.of(context, AppMotion.tabChange),
          curve: AppMotion.easeStandard,
          alignment: Alignment.topCenter,
          child:
              offline
                  ? OfflineBanner(
                    title: l10n.offlineTitle,
                    message: l10n.offlineMessage,
                  )
                  : const SizedBox(width: double.infinity),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: offline,
            child: child,
          ),
        ),
      ],
    );
  }
}
