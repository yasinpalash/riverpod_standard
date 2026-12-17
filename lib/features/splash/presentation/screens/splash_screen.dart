import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/config/app_config_provider.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/core/routes/app_route.dart';
import 'package:riverpod_standard/features/splash/presentation/providers/splash_provider.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';

@RoutePage()
class SplashScreen extends ConsumerStatefulWidget {
  static const String routeName = RouteConstants.splash;
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(_routeBySession());
  }

  /// Navigates as soon as the session check finishes; no artificial delay.
  Future<void> _routeBySession() async {
    final isLoggedIn = await ref.read(userLoginCheckProvider.future);
    if (!mounted) return;
    unawaited(
      AutoRouter.of(context).pushAndPopUntil(
        initialRouteFor(isLoggedIn: isLoggedIn),
        predicate: (_) => false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            Text(
              ref.watch(appConfigProvider).appName,
              style: theme.textTheme.titleLarge,
            ),
            Text(AppStrings.splashLoading, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
