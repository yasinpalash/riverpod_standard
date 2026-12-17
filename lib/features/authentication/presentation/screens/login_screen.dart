import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/core/errors/failure_messages.dart';
import 'package:riverpod_standard/core/routes/app_route.dart';
import 'package:riverpod_standard/core/utils/utils.dart';
import 'package:riverpod_standard/core/widgets/app_button.dart';
import 'package:riverpod_standard/features/authentication/presentation/providers/auth_provider.dart';
import 'package:riverpod_standard/features/authentication/presentation/providers/state/auth_state.dart';
import 'package:riverpod_standard/features/authentication/presentation/widgets/auth_field.dart';
import 'package:riverpod_standard/shared/providers/app_provider.dart';

@RoutePage()
class LoginScreen extends ConsumerStatefulWidget {
  static const routeName = RouteConstants.login;
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  // Demo credentials are pre-filled in debug builds only.
  final TextEditingController usernameController = TextEditingController(
    text: kDebugMode ? 'emilys' : '',
  );
  final TextEditingController passwordController = TextEditingController(
    text: kDebugMode ? 'emilyspass' : '',
  );

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authStateNotifierProvider);
    ref.listen(authStateNotifierProvider.select((value) => value), ((
      previous,
      next,
    ) {
      if (next is AuthFailure) {
        unawaited(ref.read(microInteractionServiceProvider).error());
        context.showErrorSnackBar(next.failure.userMessage);
      } else if (next is AuthSuccess) {
        unawaited(ref.read(microInteractionServiceProvider).success());
        AutoRouter.of(
          context,
        ).pushAndPopUntil(const HomeRoute(), predicate: (_) => false);
      }
    }));

    final scheme = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appTitle)),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primaryContainer, scheme.surfaceContainer],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: ContentConstraint(
                maxWidth: AppLayout.formMaxWidth,
                alignment: Alignment.center,
                child: Padding(
                  padding: EdgeInsets.all(context.gutter),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 50,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        AppStrings.welcomeBack,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurface,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.loginSubtitle,
                        style: TextStyle(
                          color: scheme.onSurface.withValues(alpha: 0.6),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 48),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.shadow.withValues(alpha: 0.05),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  AuthField(
                                    hintText: AppStrings.username,
                                    controller: usernameController,
                                    validator: AppValidator.validateUsername,
                                    textInputAction: TextInputAction.next,
                                  ),
                                  const SizedBox(height: 16),
                                  AuthField(
                                    hintText: AppStrings.password,
                                    obscureText: true,
                                    controller: passwordController,
                                    validator: AppValidator.validatePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => login(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            loginButton(isLoading: state is AuthLoading),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget loginButton({required bool isLoading}) {
    return AppButton(
      label: AppStrings.login,
      onPressed: login,
      isLoading: isLoading,
    );
  }

  void login() {
    unawaited(ref.read(microInteractionServiceProvider).buttonTap());
    context.dismissKeyboard();
    if (!(_formKey.currentState?.validate() ?? false)) {
      unawaited(ref.read(microInteractionServiceProvider).warning());
      return;
    }

    ref
        .read(authStateNotifierProvider.notifier)
        .login(
          AppHelper.normalizeWhitespace(usernameController.text),
          passwordController.text,
        );
  }
}
