import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_standard/core/usecases/usecase.dart';
import 'package:riverpod_standard/features/session/di/session_di.dart';

/// Is there a saved session? The router guard reads this.
enum SessionStatus {
  /// Still reading secure storage (app start). The splash screen shows.
  unknown,
  authenticated,
  unauthenticated,
}

/// Holds the [SessionStatus]. Login calls [signedIn], logout and an expired
/// token (HTTP 401) call [signedOut]; the router redirects by itself, so no
/// screen navigates after login or logout.
class SessionStatusNotifier extends Notifier<SessionStatus> {
  @override
  SessionStatus build() {
    unawaited(_restore());
    return SessionStatus.unknown;
  }

  Future<void> _restore() async {
    final result = await ref.read(hasSessionProvider)(const NoParams());
    if (!ref.mounted || state != SessionStatus.unknown) return;
    state = result.fold(
      (_) => SessionStatus.unauthenticated,
      (hasUser) =>
          hasUser ? SessionStatus.authenticated : SessionStatus.unauthenticated,
    );
  }

  void signedIn() => state = SessionStatus.authenticated;

  void signedOut() => state = SessionStatus.unauthenticated;
}

final sessionStatusProvider =
    NotifierProvider<SessionStatusNotifier, SessionStatus>(
      SessionStatusNotifier.new,
    );
