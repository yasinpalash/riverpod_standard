import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:neos_finance/core/constants/route_constants.dart';
import 'package:neos_finance/features/home/presentation/screens/home_shell_screen.dart';

part 'home_route.g.dart';

@TypedGoRoute<HomeRoute>(path: RouteConstants.home)
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const HomeShellScreen();
}
