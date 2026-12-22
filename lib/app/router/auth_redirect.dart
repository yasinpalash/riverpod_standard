import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_status_provider.dart';

/// The route guard. Pure (no Flutter, no Riverpod) so it is unit-tested.
///
/// Returns the location to redirect to, or `null` to stay where you are.
///
/// | session         | on splash | on login | anywhere else |
/// |-----------------|-----------|----------|---------------|
/// | unknown         | stay      | splash   | splash        |
/// | authenticated   | home      | home     | stay          |
/// | unauthenticated | login     | stay     | login         |
String? authRedirect({
  required SessionStatus status,
  required String location,
}) {
  final onSplash = location == RouteConstants.splash;
  final onLogin = location == RouteConstants.login;

  switch (status) {
    case SessionStatus.unknown:
      return onSplash ? null : RouteConstants.splash;
    case SessionStatus.authenticated:
      return onSplash || onLogin ? RouteConstants.home : null;
    case SessionStatus.unauthenticated:
      return onLogin ? null : RouteConstants.login;
  }
}
