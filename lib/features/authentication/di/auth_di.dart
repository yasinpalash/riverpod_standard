import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:neos_finance/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:neos_finance/features/authentication/domain/repositories/auth_repository.dart';
import 'package:neos_finance/features/authentication/domain/usecases/login_user.dart';
import 'package:neos_finance/features/session/di/session_di.dart';
import 'package:neos_finance/shared/providers/network_providers.dart';

// Composition root for the authentication feature.
final authDataSourceProvider = Provider<LoginUserDataSource>(
  (ref) => LoginUserRemoteDataSource(ref.watch(apiServiceProvider)),
);

final authRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => AuthenticationRepositoryImpl(ref.watch(authDataSourceProvider)),
);

final loginUserProvider = Provider(
  (ref) => LoginUser(
    ref.watch(authRepositoryProvider),
    ref.watch(sessionRepositoryProvider),
  ),
);
