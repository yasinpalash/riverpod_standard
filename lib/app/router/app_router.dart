import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_standard/app/router/auth_redirect.dart';
import 'package:riverpod_standard/core/constants/route_constants.dart';
import 'package:riverpod_standard/features/authentication/presentation/routes/login_route.dart';
import 'package:riverpod_standard/features/home/presentation/routes/home_route.dart';
import 'package:riverpod_standard/features/session/presentation/providers/session_status_provider.dart';
import 'package:riverpod_standard/features/splash/presentation/routes/splash_route.dart';
import 'package:riverpod_standard/shared/widgets/not_found_screen.dart';

/// Every route of the app. Add the new `$xxxRoute` here.
final List<RouteBase> appRoutes = [$splashRoute, $loginRoute, $homeRoute];

/// Builds the app's [GoRouter].
///
/// This file only assembles routes; each `@TypedGoRoute` lives with its
/// feature (`features/<x>/presentation/routes/`). To add a screen: create the
/// route class there, run `make gen`, then add its `$xxxRoute` to [appRoutes].
GoRouter createAppRouter({
  String initialLocation = RouteConstants.splash,
  GoRouterRedirect? redirect,
  Listenable? refreshListenable,
  List<RouteBase>? routes,
}) => GoRouter(
  initialLocation: initialLocation,
  redirect: redirect,
  refreshListenable: refreshListenable,
  routes: routes ?? appRoutes,
  // A path no route matches (bad deep link, stale route).
  errorBuilder: (context, state) => const NotFoundScreen(),
);

/// Routes the router uses. Tests override it with light stub screens.
final appRoutesProvider = Provider<List<RouteBase>>((ref) => appRoutes);

/// The single router of the app. It re-runs the guard whenever the session
/// changes, so login, logout and token expiry navigate by themselves.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionStatusProvider, (_, _) => refresh.value++);

  final router = createAppRouter(
    refreshListenable: refresh,
    routes: ref.watch(appRoutesProvider),
    redirect:
        (context, state) => authRedirect(
          status: ref.read(sessionStatusProvider),
          location: state.matchedLocation,
        ),
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
