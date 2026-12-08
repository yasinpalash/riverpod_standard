import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/app/app.dart';
import 'package:riverpod_standard/app/observers.dart';
import 'package:riverpod_standard/config/app_config.dart';
import 'package:riverpod_standard/config/app_config_provider.dart';
import 'package:riverpod_standard/core/logging/logging.dart';
import 'package:riverpod_standard/core/system/system_ui_config.dart';

Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  config.validate();
  AppLogger.info(
    'Starting ${config.appName} in ${config.environment.name} environment',
  );

  SystemUiConfig.apply(
    WidgetsBinding.instance.platformDispatcher.platformBrightness,
  );

  runApp(
    ProviderScope(
      observers: [Observers()],
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const MyApp(),
    ),
  );
}
