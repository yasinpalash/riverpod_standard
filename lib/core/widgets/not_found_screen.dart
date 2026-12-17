import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/routes/app_route.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';

/// Shown for any route the app does not know (bad deep link, stale route).
@RoutePage()
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            const Text(AppStrings.pageNotFound),
            FilledButton(
              // Splash re-checks the session and picks Home or Login.
              onPressed: () => context.router.replaceAll([const SplashRoute()]),
              child: const Text(AppStrings.goBack),
            ),
          ],
        ),
      ),
    );
  }
}
