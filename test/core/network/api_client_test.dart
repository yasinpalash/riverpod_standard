import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neos_finance/core/auth/token_store.dart';
import 'package:neos_finance/core/monitoring/error_reporter.dart';
import 'package:neos_finance/core/network/api_client.dart';
import 'package:neos_finance/core/network/events/network_event_bus.dart';

import '../../support/fakes.dart';

void main() {
  group('ApiClient', () {
    test('configures Dio base options and default headers', () {
      final dio = Dio();
      final client = ApiClient(
        baseUrl: 'https://example.com',
        enableLogging: false,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        connectivityService: FakeConnectivity(),
        tokenStore: TokenStore(FakeSecureStorage()),
        networkEventBus: NetworkEventBus(),
        errorReporter: const NoopErrorReporter(),
        dio: dio,
      );

      expect(client.dio.options.baseUrl, 'https://example.com');
      expect(client.dio.options.connectTimeout, const Duration(seconds: 10));
      expect(client.dio.options.receiveTimeout, const Duration(seconds: 20));
      expect(
        client.dio.options.headers,
        containsPair('Accept', 'application/json'),
      );
      expect(
        client.dio.options.headers,
        containsPair('Content-Type', 'application/json'),
      );
    });
  });
}
