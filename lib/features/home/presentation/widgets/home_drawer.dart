import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/app/router/app_route.dart';
import 'package:riverpod_standard/features/session/presentation/providers/current_user_provider.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_provider.dart';
import 'package:riverpod_standard/shared/providers/service_providers.dart';
import 'package:riverpod_standard/shared/providers/theme_provider.dart';

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).asData?.value;
    return SafeArea(
      bottom: false,
      child: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              margin: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
              ),
              accountName: Text(
                currentUser?.firstName ?? '',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              accountEmail: Text(
                currentUser?.email ?? '',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              currentAccountPicture: CircleAvatar(
                backgroundImage:
                    (currentUser?.image.isNotEmpty ?? false)
                        ? NetworkImage(currentUser!.image)
                        : null,
                child:
                    (currentUser?.image.isNotEmpty ?? false)
                        ? null
                        : const Icon(Icons.person),
              ),
              otherAccountsPictures: [
                InkWell(
                  onTap: () async {
                    unawaited(
                      ref.read(microInteractionServiceProvider).warning(),
                    );
                    await ref.read(logoutProvider)();
                    if (!context.mounted) return;
                    unawaited(
                      AutoRouter.of(context).pushAndPopUntil(
                        const LoginRoute(),
                        predicate: (_) => false,
                      ),
                    );
                  },
                  child: CircleAvatar(
                    child: Icon(
                      Icons.logout,
                      color: Theme.of(context).iconTheme.color,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    unawaited(
                      ref.read(microInteractionServiceProvider).buttonTap(),
                    );
                    ref.read(appThemeProvider.notifier).toggleTheme();
                  },
                  child: CircleAvatar(
                    child: Icon(
                      Theme.of(context).brightness == Brightness.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      color: Theme.of(context).iconTheme.color,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
