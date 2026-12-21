import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/l10n/app_localizations_en.dart';
import 'package:riverpod_standard/l10n/l10n.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/failures.dart';
import 'package:riverpod_standard/core/errors/http_status_mapper.dart';

final _l10n = AppLocalizationsEn();

void main() {
  group('HttpStatusMapper.toCode', () {
    test('maps known statuses', () {
      expect(HttpStatusMapper.toCode(400), FailureCode.badRequest);
      expect(HttpStatusMapper.toCode(401), FailureCode.unauthorized);
      expect(HttpStatusMapper.toCode(404), FailureCode.notFound);
      expect(HttpStatusMapper.toCode(409), FailureCode.conflict);
      expect(HttpStatusMapper.toCode(422), FailureCode.validation);
      expect(HttpStatusMapper.toCode(429), FailureCode.rateLimited);
      expect(HttpStatusMapper.toCode(503), FailureCode.server);
      expect(HttpStatusMapper.toCode(null), FailureCode.unknown);
    });
  });

  group('_l10n.failureMessage(Failure)', () {
    test('never shows backend text, even for client errors', () {
      const failure = Failure(
        code: FailureCode.badRequest,
        serverMessage: 'SQL error near "users"',
      );
      expect(_l10n.failureMessage(failure), _l10n.badRequestError);
    });

    test('every code has a non-empty message', () {
      for (final code in FailureCode.values) {
        expect(
          _l10n.failureMessage(Failure(code: code)),
          isNotEmpty,
          reason: '$code',
        );
      }
    });

    test('falls back to a code-based message without a server message', () {
      const failure = Failure(code: FailureCode.noConnection);
      expect(_l10n.failureMessage(failure), _l10n.noInternetConnection);
    });

    test('never shows backend text for server errors', () {
      const failure = Failure(
        code: FailureCode.server,
        serverMessage: 'NullPointerException at Foo.java:12',
      );
      expect(_l10n.failureMessage(failure), _l10n.serverError);
    });

    test('never shows diagnostic text for unknown failures', () {
      const failure = Failure(
        code: FailureCode.unknown,
        serverMessage: 'stack trace here',
        identifier: 'DioException ...',
      );
      expect(_l10n.failureMessage(failure), _l10n.somethingWentWrong);
    });
  });
}
