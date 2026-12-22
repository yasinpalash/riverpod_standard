import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/widgets/adaptive_scaffold.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/utils/utils.dart';
import 'package:neos_finance/features/session/presentation/providers/current_user_provider.dart';
import 'package:neos_finance/features/session/presentation/providers/session_provider.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';
import 'package:neos_finance/shared/providers/theme_provider.dart';

/// "More" tab: the signed-in user, theme and log out (replaces the old drawer).
class MoreTab extends ConsumerWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).asData?.value;
    final isDark = ref.watch(appThemeProvider) == ThemeMode.dark;
    final c = Theme.of(context).colorScheme;
    final hasImage = user?.image.isNotEmpty ?? false;

    return AdaptiveScaffold(
      appBar: AppBar(title: Text(context.l10n.more)),
      body: ContentConstraint(
        maxWidth: AppLayout.contentMaxWidth,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(AppSpacing.md),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundImage: hasImage ? NetworkImage(user!.image) : null,
                  child: hasImage ? null : const Icon(AppIcons.user),
                ),
                title: Text(user?.firstName ?? ''),
                subtitle: Text(user?.email ?? ''),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(AppIcons.darkMode),
                    title: Text(context.l10n.darkMode),
                    value: isDark,
                    onChanged: (_) {
                      unawaited(
                        ref.read(microInteractionServiceProvider).buttonTap(),
                      );
                      ref.read(appThemeProvider.notifier).toggleTheme();
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(AppIcons.logout, color: c.error),
                    title: Text(
                      context.l10n.logout,
                      style: TextStyle(color: c.error),
                    ),
                    onTap: () async {
                      unawaited(
                        ref.read(microInteractionServiceProvider).warning(),
                      );
                      // The router guard sends the user to Login.
                      await ref.read(logoutProvider)();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
