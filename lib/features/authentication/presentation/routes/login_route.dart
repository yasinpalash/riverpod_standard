import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/features/authentication/presentation/screens/login_screen.dart';

part 'login_route.g.dart';

@TypedGoRoute<LoginRoute>(path: RouteConstants.login)
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const LoginScreen();
}
