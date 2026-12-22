import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/config/app_config_provider.dart';
import 'package:riverpod_standard/l10n/l10n.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';

class SplashScreen extends ConsumerStatefulWidget {
  static const String routeName = RouteConstants.splash;
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  // No navigation here: the router guard (app/router/auth_redirect.dart)
  // leaves the splash as soon as the session check finishes.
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
            Text(context.l10n.splashLoading, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
