import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/app/router/auth_redirect.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_status_provider.dart';

void main() {
  String? go(SessionStatus status, String location) =>
      authRedirect(status: status, location: location);

  group('session unknown (app is still starting)', () {
    test('stays on splash', () {
      expect(go(SessionStatus.unknown, RouteConstants.splash), isNull);
    });
    test('every other page waits on splash', () {
      expect(
        go(SessionStatus.unknown, RouteConstants.home),
        RouteConstants.splash,
      );
      expect(
        go(SessionStatus.unknown, RouteConstants.login),
        RouteConstants.splash,
      );
    });
  });

  group('authenticated', () {
    test('splash and login lead to home', () {
      expect(
        go(SessionStatus.authenticated, RouteConstants.splash),
        RouteConstants.home,
      );
      expect(
        go(SessionStatus.authenticated, RouteConstants.login),
        RouteConstants.home,
      );
    });
    test('home and unknown pages are left alone', () {
      expect(go(SessionStatus.authenticated, RouteConstants.home), isNull);
      expect(go(SessionStatus.authenticated, '/does-not-exist'), isNull);
    });
  });

  group('unauthenticated', () {
    test('login is left alone', () {
      expect(go(SessionStatus.unauthenticated, RouteConstants.login), isNull);
    });
    test('splash, home and deep links lead to login', () {
      expect(
        go(SessionStatus.unauthenticated, RouteConstants.splash),
        RouteConstants.login,
      );
      expect(
        go(SessionStatus.unauthenticated, RouteConstants.home),
        RouteConstants.login,
      );
      expect(
        go(SessionStatus.unauthenticated, '/anything'),
        RouteConstants.login,
      );
    });
  });
}
