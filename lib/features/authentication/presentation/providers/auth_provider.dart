import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/features/authentication/presentation/providers/state/auth_notifier.dart';
import 'package:neos_finance/features/authentication/presentation/providers/state/auth_state.dart';

final authStateNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
