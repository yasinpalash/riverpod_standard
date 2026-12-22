import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_standard/core/result/either.dart';
import 'package:riverpod_standard/core/errors/failures.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/features/session/di/session_di.dart';
import 'package:riverpod_standard/features/session/domain/repositories/session_repository.dart';
import 'package:riverpod_standard/features/session/presentation/providers/current_user_provider.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_provider.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_status_provider.dart';

import '../../support/fakes.dart';
import 'package:riverpod_standard/shared/providers/storage_providers.dart';

class _MockSessionRepository extends Mock implements SessionRepository {}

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

  group('sessionStatusProvider', () {
    late _MockSessionRepository repo;

    ProviderContainer containerWith({required bool hasUser}) {
      repo = _MockSessionRepository();
      when(() => repo.hasUser()).thenAnswer((_) async => Right(hasUser));
      when(() => repo.deleteUser()).thenAnswer((_) async => const Right(null));
      final c = ProviderContainer(
        overrides: [sessionRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('is unknown until storage has been read', () {
      final c = containerWith(hasUser: true);
      expect(c.read(sessionStatusProvider), SessionStatus.unknown);
    });

    test('becomes authenticated when a session is saved', () async {
      final c = containerWith(hasUser: true);
      c.read(sessionStatusProvider);
      await pumpEventQueue();
      expect(c.read(sessionStatusProvider), SessionStatus.authenticated);
    });

    test('becomes unauthenticated when there is no session', () async {
      final c = containerWith(hasUser: false);
      c.read(sessionStatusProvider);
      await pumpEventQueue();
      expect(c.read(sessionStatusProvider), SessionStatus.unauthenticated);
    });

    test('a storage error counts as signed out', () async {
      repo = _MockSessionRepository();
      when(
        () => repo.hasUser(),
      ).thenAnswer((_) async => const Left(Failure(code: FailureCode.cache)));
      final c = ProviderContainer(
        overrides: [sessionRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      c.read(sessionStatusProvider);
      await pumpEventQueue();
      expect(c.read(sessionStatusProvider), SessionStatus.unauthenticated);
    });

    test(
      'a login that finishes first is not overwritten by the restore',
      () async {
        final c = containerWith(hasUser: false);
        c.read(sessionStatusProvider.notifier).signedIn();
        await pumpEventQueue();
        expect(c.read(sessionStatusProvider), SessionStatus.authenticated);
      },
    );

    test('logout deletes the session and signs out', () async {
      final c = containerWith(hasUser: true);
      c.read(sessionStatusProvider);
      await pumpEventQueue();

      await c.read(logoutProvider)();

      verify(() => repo.deleteUser()).called(1);
      expect(c.read(sessionStatusProvider), SessionStatus.unauthenticated);
    });
  });
}
