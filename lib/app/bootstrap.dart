import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/app/app.dart';
import 'package:riverpod_standard/app/global_error_handlers.dart';
import 'package:riverpod_standard/app/observers.dart';
import 'package:riverpod_standard/config/app_config.dart';
import 'package:riverpod_standard/config/app_config_provider.dart';
import 'package:riverpod_standard/core/logging/logging.dart';
import 'package:riverpod_standard/core/monitoring/error_reporter.dart';
import 'package:riverpod_standard/core/system/system_ui_config.dart';
import 'package:riverpod_standard/shared/providers/app_provider.dart';

/// Starts the app. Pass a production [ErrorReporter] (Sentry, Crashlytics...)
/// to receive uncaught errors; the default only logs them.
Future<void> bootstrap(
  AppConfig flavorConfig, {
  ErrorReporter errorReporter = const LoggingErrorReporter(),
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = flavorConfig.applyOverrides(
    baseUrl: const String.fromEnvironment('BASE_URL'),
    appName: const String.fromEnvironment('APP_NAME'),
  )..validate();
  installGlobalErrorHandlers(errorReporter);
  AppLogger.info(
    'Starting ${config.appName} in ${config.environment.name} environment',
  );

  SystemUiConfig.apply(
    WidgetsBinding.instance.platformDispatcher.platformBrightness,
  );

  runApp(
    ProviderScope(
      observers: [Observers()],
      overrides: [
        appConfigProvider.overrideWithValue(config),
        errorReporterProvider.overrideWithValue(errorReporter),
      ],
      child: const MyApp(),
    ),
  );
}
