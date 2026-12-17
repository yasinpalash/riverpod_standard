import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/config/app_config_provider.dart';
import 'package:riverpod_standard/core/network/events/network_event.dart';
import 'package:riverpod_standard/core/routes/app_route.dart';
import 'package:riverpod_standard/core/system/system_ui_config.dart';
import 'package:riverpod_standard/core/theme/app_theme.dart';
import 'package:riverpod_standard/core/utils/responsive/responsive.dart';
import 'package:riverpod_standard/core/widgets/internet_status_banner.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_provider.dart';
import 'package:riverpod_standard/shared/providers/app_provider.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final AppRouter _appRouter = AppRouter();
  // MyApp's context sits above MaterialApp, so it cannot look up a
  // ScaffoldMessenger; the key reaches the one MaterialApp creates.
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    final appConfig = ref.watch(appConfigProvider);
    final themeMode = ref.watch(appThemeProvider);

    ref.listen(networkEventProvider, (_, next) {
      final event = next.value;
      if (event == null) {
        return;
      }

      switch (event.type) {
        case NetworkEventType.unauthorized:
          unawaited(ref.read(logoutProvider)());
          unawaited(_appRouter.replaceAll([const LoginRoute()]));
          _showSnackBar(event.message);
          break;
        case NetworkEventType.serverError:
          _showSnackBar(event.message);
          break;
      }
    });

    return MaterialApp.router(
      title: appConfig.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      scaffoldMessengerKey: _messengerKey,
      routerConfig: _appRouter.config(),
      debugShowCheckedModeBanner: !appConfig.isProd,
      builder: (context, child) {
        return AnnotatedRegion(
          value: SystemUiConfig.overlayStyleFor(Theme.of(context).brightness),
          child: ResponsiveTextScope(
            child: Stack(
              children: [
                if (child != null) child,
                const InternetStatusBanner(),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSnackBar(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }
}
