import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/constants/route_constants.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/utils.dart';
import 'package:neos_finance/core/widgets/app_button.dart';
import 'package:neos_finance/core/widgets/app_logo.dart';
import 'package:neos_finance/features/authentication/presentation/providers/auth_provider.dart';
import 'package:neos_finance/features/authentication/presentation/providers/state/auth_state.dart';
import 'package:neos_finance/features/authentication/presentation/widgets/auth_field.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

/// A01 Sign in, measured on the handoff (password sign-in only; the
/// Microsoft / directory buttons, "or with password" and "Forgot password?"
/// wait for their backend):
///
/// sky wash at the top; 48 px logo; "Sign in" 28 / 700; subtitle 15 text-2;
/// "Work email" and "Password" fields with labels; the failure in red under
/// the password (not a snackbar); a full-width primary "Sign in"; the
/// version at the bottom. 24 px side padding, width-capped on tablets.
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

  static const double _logo = 48;

  /// Sky wash strength (#E1F2FD at the top on A01).
  static const double _wash = 0.12;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authStateNotifierProvider);
    final version = ref.watch(appVersionProvider).value;
    ref.listen(authStateNotifierProvider, (previous, next) {
      final haptics = ref.read(microInteractionServiceProvider);
      if (next is AuthFailure) {
        unawaited(haptics.error());
      } else if (next is AuthSuccess) {
        unawaited(haptics.success());
      }
    });

    final s = context.colors;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: const Alignment(0, -0.4),
            colors: [
              s.primary.withValues(alpha: _wash),
              s.primary.withValues(alpha: 0),
            ],
          ),
        ),
        child: SafeArea(
          // Fills the screen so the version sits at the bottom; scrolls when
          // the keyboard or a short landscape screen leaves too little room.
          // Centres a width-capped form with side padding (not Align), so
          // SliverFillRemaining measures the form at its real width.
          child: LayoutBuilder(
            builder: (context, box) {
              final side = math.max(
                AppSpacing.lg,
                (box.maxWidth - AppLayout.formMaxWidth) / 2 + AppSpacing.lg,
              );
              return CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        side,
                        AppSpacing.xl,
                        side,
                        AppSpacing.lg,
                      ),
                      child: AutofillGroup(
                        child: _form(context, state, version),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, AuthState state, String? version) {
    final l10n = context.l10n;
    final s = context.colors;
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppLogo(size: _logo),
        ),
        const SizedBox(height: AppSpacing.compact),
        Semantics(
          header: true,
          child: Text(
            l10n.signInTitle,
            style: AppTextStyles.headlineLarge.copyWith(color: s.onSurface),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.signInSubtitle,
          style: AppTextStyles.bodyMedium.copyWith(color: s.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthField(
                label: l10n.workEmail,
                controller: usernameController,
                validator: AppValidator.validateUsername,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.username,
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AuthField(
                label: l10n.password,
                obscureText: true,
                controller: passwordController,
                validator: AppValidator.validatePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => login(),
              ),
            ],
          ),
        ),
        if (state is AuthFailure) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.failureMessage(state.failure),
              style: AppTextStyles.labelSmall.copyWith(color: s.error),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.signIn,
          onPressed: login,
          isLoading: state is AuthLoading,
          gradient: c.primaryGradient,
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Spacer(),
        if (version != null)
          Text(
            l10n.appVersionLabel(version),
            textAlign: TextAlign.center,
            style: AppTextStyles.labelSmall
                .withWeight(FontWeight.w400)
                .copyWith(color: c.muted),
          ),
      ],
    );
  }

  void login() {
    unawaited(ref.read(microInteractionServiceProvider).buttonTap());
    context.dismissKeyboard();
    if (!(_formKey.currentState?.validate() ?? false)) {
      unawaited(ref.read(microInteractionServiceProvider).warning());
      return;
    }
    TextInput.finishAutofillContext();

    ref
        .read(authStateNotifierProvider.notifier)
        .login(
          AppHelper.normalizeWhitespace(usernameController.text),
          passwordController.text,
        );
  }
}
