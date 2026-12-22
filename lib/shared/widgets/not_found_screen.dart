import 'package:go_router/go_router.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/l10n/l10n.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';

/// Shown for any route the app does not know (bad deep link, stale route).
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
            Text(context.l10n.pageNotFound),
            FilledButton(
              // Splash re-checks the session and picks Home or Login.
              onPressed: () => context.go(RouteConstants.splash),
              child: Text(context.l10n.goBack),
            ),
          ],
        ),
      ),
    );
  }
}
