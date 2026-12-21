import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/app/app.dart';
import 'package:riverpod_standard/config/app_config.dart';
import 'package:riverpod_standard/config/app_config_provider.dart';
import 'package:riverpod_standard/l10n/app_localizations_en.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';

import '../support/fakes.dart';
import 'package:riverpod_standard/shared/providers/storage_providers.dart';
import 'package:riverpod_standard/shared/providers/service_providers.dart';
import 'package:riverpod_standard/shared/providers/network_providers.dart';

final _l10n = AppLocalizationsEn();

void main() {
  late FakeSecureStorage secure;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    secure = FakeSecureStorage();
    container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(devConfig),
        secureStorageProvider.overrideWithValue(secure),
        storageServiceProvider.overrideWithValue(FakeLocalStorage()),
        connectivityServiceProvider.overrideWithValue(FakeConnectivity()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    // Let the splash timer fire and navigate to login (no stored user).
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  testWidgets('splash goes to Login right after the session check', (
    tester,
  ) async {
    secure = FakeSecureStorage();
    container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(devConfig),
        secureStorageProvider.overrideWithValue(secure),
        storageServiceProvider.overrideWithValue(FakeLocalStorage()),
        connectivityServiceProvider.overrideWithValue(FakeConnectivity()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    // No fixed 2-second wait: a short pump is enough.
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.splashLoading), findsNothing);
    expect(find.text(_l10n.welcomeBack), findsOneWidget);
  });

  testWidgets('server error event shows a snackbar without crashing', (
    tester,
  ) async {
    await pumpApp(tester);

    container
        .read(networkEventBusProvider)
        .publish(const NetworkEvent(type: NetworkEventType.serverError));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(_l10n.serverError), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 10)); // snackbar auto-dismiss
    await tester.pumpAndSettle();
  });

  testWidgets('unauthorized event shows a snackbar without crashing', (
    tester,
  ) async {
    await pumpApp(tester);

    container
        .read(networkEventBusProvider)
        .publish(const NetworkEvent(type: NetworkEventType.unauthorized));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // Two copies can exist briefly while the login route replaces the old one.
    expect(find.text(_l10n.sessionExpired), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 10)); // snackbar auto-dismiss
    await tester.pumpAndSettle();
  });
}
