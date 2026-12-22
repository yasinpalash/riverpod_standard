import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_standard/features/authentication/di/auth_di.dart';
import 'package:riverpod_standard/features/authentication/domain/usecases/login_user.dart';
import 'package:riverpod_standard/features/authentication/presentation/providers/state/auth_state.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_status_provider.dart';

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState.initial();

  Future<void> login(String username, String password) async {
    if (state is AuthLoading) return;
    state = const AuthState.loading();
    final result = await ref.read(loginUserProvider)(
      LoginParams(username: username, password: password),
    );
    state = result.fold(AuthState.failure, (_) => const AuthState.success());
    if (state is AuthSuccess) {
      // The router guard sees this and moves the user to Home.
      ref.read(sessionStatusProvider.notifier).signedIn();
    }
  }
}
