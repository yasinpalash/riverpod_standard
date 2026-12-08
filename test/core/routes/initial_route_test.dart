import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/routes/app_route.dart';

void main() {
  test('logged-in users go Home', () {
    expect(initialRouteFor(isLoggedIn: true), isA<HomeRoute>());
  });

  test('everyone else goes to Login', () {
    expect(initialRouteFor(isLoggedIn: false), isA<LoginRoute>());
  });
}
