import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/features/session/presentation/providers/current_user_provider.dart';
import 'package:riverpod_standard/features/splash/presentation/providers/splash_provider.dart';

import '../../support/fakes.dart';
import 'package:riverpod_standard/shared/providers/storage_providers.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(FakeSecureStorage())],
    );
    addTearDown(container.dispose);
  });

  // autoDispose = state is dropped once nothing listens, so the next user
  // never sees the previous user's data.
  test('currentUserProvider is disposed when no longer listened to', () async {
    final sub = container.listen(currentUserProvider, (_, _) {});
    await container.read(currentUserProvider.future);
    expect(container.read(currentUserProvider.exists), isTrue);

    sub.close();
    await Future<void>.delayed(Duration.zero);

    expect(container.read(currentUserProvider.exists), isFalse);
  });

  test(
    'userLoginCheckProvider is disposed when no longer listened to',
    () async {
      final sub = container.listen(userLoginCheckProvider, (_, _) {});
      expect(await container.read(userLoginCheckProvider.future), isFalse);

      sub.close();
      await Future<void>.delayed(Duration.zero);

      expect(container.read(userLoginCheckProvider.exists), isFalse);
    },
  );
}
