import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/constants/app_strings.dart';
import 'package:riverpod_standard/core/errors/failure_code.dart';
import 'package:riverpod_standard/core/errors/failure_messages.dart';
import 'package:riverpod_standard/core/errors/failures.dart';
import 'package:riverpod_standard/core/errors/http_status_mapper.dart';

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

  group('Failure.userMessage', () {
    test('never shows backend text, even for client errors', () {
      const failure = Failure(
        code: FailureCode.badRequest,
        serverMessage: 'SQL error near "users"',
      );
      expect(failure.userMessage, AppStrings.badRequestError);
    });

    test('every code has a non-empty message', () {
      for (final code in FailureCode.values) {
        expect(Failure(code: code).userMessage, isNotEmpty, reason: '$code');
      }
    });

    test('falls back to a code-based message without a server message', () {
      const failure = Failure(code: FailureCode.noConnection);
      expect(failure.userMessage, AppStrings.noInternetConnection);
    });

    test('never shows backend text for server errors', () {
      const failure = Failure(
        code: FailureCode.server,
        serverMessage: 'NullPointerException at Foo.java:12',
      );
      expect(failure.userMessage, AppStrings.serverError);
    });

    test('never shows diagnostic text for unknown failures', () {
      const failure = Failure(
        code: FailureCode.unknown,
        serverMessage: 'stack trace here',
        identifier: 'DioException ...',
      );
      expect(failure.userMessage, AppStrings.somethingWentWrong);
    });
  });
}
