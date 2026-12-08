import 'package:riverpod_standard/config/app_environment.dart';

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.baseUrl,
    required this.enableLogging,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  final AppEnvironment environment;
  final String appName;
  final String baseUrl;
  final bool enableLogging;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  bool get isDev => environment == AppEnvironment.dev;
  bool get isStaging => environment == AppEnvironment.staging;
  bool get isProd => environment == AppEnvironment.prod;

  /// Returns a copy with build-time overrides applied (empty = keep default).
  /// Values come from `--dart-define-from-file=env/<flavor>.json`. The app
  /// name is not overridable: it belongs to the flavor (native launcher name in
  /// `android/app/build.gradle.kts`, in-app name in the flavor config below).
  AppConfig applyOverrides({String baseUrl = ''}) => AppConfig(
    environment: environment,
    appName: appName,
    baseUrl: baseUrl.trim().isEmpty ? this.baseUrl : baseUrl.trim(),
    enableLogging: enableLogging,
    connectTimeout: connectTimeout,
    receiveTimeout: receiveTimeout,
  );

  /// Hosts that are never a real production backend.
  static final RegExp _placeholderHost = RegExp(
    r'(^|\.)(localhost|example\.(com|org|net)|your-company\.com|invalid|test|local)$|^127\.|^10\.0\.2\.2$|^0\.0\.0\.0$',
  );

  void validate() {
    if (appName.trim().isEmpty) {
      throw StateError('appName cannot be empty');
    }

    final uri = Uri.tryParse(baseUrl);
    if (baseUrl.trim().isEmpty ||
        uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority) {
      throw StateError('Invalid baseUrl: $baseUrl');
    }

    if (isProd) {
      if (uri.scheme != 'https') {
        throw StateError('Production baseUrl must use https: $baseUrl');
      }
      if (_placeholderHost.hasMatch(uri.host)) {
        throw StateError('Production baseUrl is a placeholder: $baseUrl');
      }
    }

    if (connectTimeout <= Duration.zero) {
      throw StateError('connectTimeout must be greater than zero');
    }

    if (receiveTimeout <= Duration.zero) {
      throw StateError('receiveTimeout must be greater than zero');
    }
  }
}

const AppConfig devConfig = AppConfig(
  environment: AppEnvironment.dev,
  appName: 'Riverpod Standard Dev',
  baseUrl: 'https://dummyjson.com',
  enableLogging: true,
  connectTimeout: Duration(seconds: 20),
  receiveTimeout: Duration(seconds: 20),
);

const AppConfig stagingConfig = AppConfig(
  environment: AppEnvironment.staging,
  appName: 'Riverpod Standard Staging',
  baseUrl: 'https://dummyjson.com', // demo backend; set env/staging.json
  enableLogging: true,
  connectTimeout: Duration(seconds: 20),
  receiveTimeout: Duration(seconds: 20),
);

const AppConfig prodConfig = AppConfig(
  environment: AppEnvironment.prod,
  appName: 'Riverpod Standard',
  baseUrl: 'https://dummyjson.com',
  enableLogging: false,
  connectTimeout: Duration(seconds: 15),
  receiveTimeout: Duration(seconds: 15),
);
