import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/features/session/di/session_di.dart';
import 'package:neos_finance/features/session/presentation/providers/session_status_provider.dart';

/// UI-facing session actions, so other features never touch session
/// use cases or DI directly.
final logoutProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(deleteSessionProvider)(const NoParams());
    ref.read(sessionStatusProvider.notifier).signedOut();
  };
});
