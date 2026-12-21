import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_standard/core/services/connectivity_service.dart';
import 'package:riverpod_standard/core/services/haptic_service.dart';
import 'package:riverpod_standard/core/services/micro_interaction_service.dart';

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
