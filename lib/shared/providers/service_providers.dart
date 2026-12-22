import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:neos_finance/core/services/connectivity_service.dart';
import 'package:neos_finance/core/services/haptic_service.dart';
import 'package:neos_finance/core/services/micro_interaction_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(),
);

final connectivityStatusProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).onConnectivityChanged;
});

final hapticServiceProvider = Provider<HapticService>(
  (ref) => const HapticService(),
);

final microInteractionServiceProvider = Provider<MicroInteractionService>(
  (ref) => MicroInteractionService(ref.watch(hapticServiceProvider)),
);

/// The installed app version ("1.0.0"), for the splash footer and support.
final appVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);
