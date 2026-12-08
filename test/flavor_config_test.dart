import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/config/app_config.dart';
import 'package:riverpod_standard/config/app_environment.dart';

void main() {
  group('flavor config', () {
    test('dev config is valid', () {
      expect(() => devConfig.validate(), returnsNormally);
      expect(devConfig.environment, AppEnvironment.dev);
      expect(devConfig.enableLogging, isTrue);
    });

    test('staging config is valid', () {
      expect(() => stagingConfig.validate(), returnsNormally);
      expect(stagingConfig.environment, AppEnvironment.staging);
      expect(stagingConfig.enableLogging, isTrue);
    });

    test('prod config is valid', () {
      expect(() => prodConfig.validate(), returnsNormally);
      expect(prodConfig.environment, AppEnvironment.prod);
      expect(prodConfig.enableLogging, isFalse);
    });

    group('production guard', () {
      AppConfig prodWith(String url) => prodConfig.applyOverrides(baseUrl: url);

      test('rejects http', () {
        expect(
          () => prodWith('http://api.company.com').validate(),
          throwsStateError,
        );
      });

      test('rejects placeholder and local hosts', () {
        for (final url in [
          'https://localhost',
          'https://example.com',
          'https://10.0.2.2',
          'https://127.0.0.1',
          'https://api.test',
          'https://api.your-company.com',
        ]) {
          expect(() => prodWith(url).validate(), throwsStateError, reason: url);
        }
      });

      test('accepts a real https host', () {
        expect(
          () => prodWith('https://api.company.com').validate(),
          returnsNormally,
        );
      });

      test('the same placeholders are fine outside prod', () {
        expect(
          () =>
              devConfig
                  .applyOverrides(baseUrl: 'http://10.0.2.2:3000')
                  .validate(),
          returnsNormally,
        );
      });
    });

    test('BASE_URL override replaces the default; empty keeps it', () {
      final c = devConfig.applyOverrides(baseUrl: ' https://api.x.com ');
      expect(c.baseUrl, 'https://api.x.com');
      expect(c.appName, devConfig.appName); // the name belongs to the flavor
      expect(devConfig.applyOverrides().baseUrl, devConfig.baseUrl);
    });
  });
}
