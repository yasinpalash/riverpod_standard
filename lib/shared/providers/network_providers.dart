import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_standard/config/app_config_provider.dart';
import 'package:riverpod_standard/core/network/api_client.dart';
import 'package:riverpod_standard/core/network/api_service.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';
import 'package:riverpod_standard/core/network/events/network_event_bus.dart';
import 'package:riverpod_standard/shared/providers/monitoring_providers.dart';
import 'package:riverpod_standard/shared/providers/service_providers.dart';
import 'package:riverpod_standard/shared/providers/storage_providers.dart';

final networkEventBusProvider = Provider<NetworkEventBus>((ref) {
  final eventBus = NetworkEventBus();
  ref.onDispose(eventBus.dispose);
  return eventBus;
});

final networkEventProvider = StreamProvider<NetworkEvent>(
  (ref) => ref.watch(networkEventBusProvider).stream,
);

final apiServiceProvider = Provider<ApiService>((ref) {
  final appConfig = ref.watch(appConfigProvider);

  return ApiClient(
    baseUrl: appConfig.baseUrl,
    enableLogging: appConfig.enableLogging,
    connectTimeout: appConfig.connectTimeout,
    receiveTimeout: appConfig.receiveTimeout,
    connectivityService: ref.watch(connectivityServiceProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    networkEventBus: ref.watch(networkEventBusProvider),
    errorReporter: ref.watch(errorReporterProvider),
  );
});
