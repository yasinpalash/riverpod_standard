import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:neos_finance/core/constants/route_constants.dart';
import 'package:neos_finance/features/splash/presentation/screens/splash_screen.dart';

part 'splash_route.g.dart';

@TypedGoRoute<SplashRoute>(path: RouteConstants.splash)
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SplashScreen();
}
