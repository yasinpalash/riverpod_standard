import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/features/session/di/session_di.dart';
import 'package:neos_finance/features/session/domain/entities/user.dart';

final currentUserProvider = FutureProvider.autoDispose<User?>((ref) async {
  final result = await ref.watch(getCurrentUserProvider)(const NoParams());
  return result.fold((_) => null, (user) => user);
});
