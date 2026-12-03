import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_pro/features/auth/presentation/pages/register_page.dart';

import '../../features/auth/application/me_notifier.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/boot/presentation/boot_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/paywall/presentation/parent_plus_paywall.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../auth/session_events.dart';

abstract final class AppRoutes {
  static const boot = '/boot';
  static const splash = '/splash';
  static const register = '/register';
  static const login = '/login';
  static const home = '/home';
  static const parentPlus = '/parent-plus';
}

/// Routes reachable without a session.
const _publicRoutes = {AppRoutes.splash, AppRoutes.login, AppRoutes.register};

/// Role-aware guards: route -> required permission (from GET /me).
/// Example: '/players/new': 'players.create'
const _permissionByRoute = <String, String>{};

GoRouter buildRouter(MeNotifier me, SessionEvents events) {
  final router = GoRouter(
    initialLocation: AppRoutes.boot,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: me,
    routes: [
      GoRoute(path: AppRoutes.boot, builder: (_, __) => const BootPage()),
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashPage()),

      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginPage()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomePage()),
      GoRoute(
        path: AppRoutes.parentPlus,
        builder: (_, __) => const ParentPlusPaywall(),
      ),
    ],
    redirect: (context, state) {
      final loc = state.matchedLocation;
      switch (me.status) {
        case MeStatus.unknown:
        case MeStatus.loading:
        case MeStatus.failed:
          return loc == AppRoutes.boot ? null : AppRoutes.boot;
        case MeStatus.unauthenticated:
          if (loc == AppRoutes.boot) return AppRoutes.splash;
          return _publicRoutes.contains(loc) ? null : AppRoutes.login;
        case MeStatus.authenticated:
          if (loc == AppRoutes.boot || _publicRoutes.contains(loc)) {
            return AppRoutes.home;
          }
          final need = _permissionByRoute[loc];
          if (need != null && !me.can(need)) return AppRoutes.home;
          return null;
      }
    },
  );

  // App-lifetime subscription (router is a singleton).
  events.stream.listen((event) {
    switch (event) {
      case SessionEvent.expired:
        // Token already cleared by AuthInterceptor. Clearing the session
        // notifies the router, whose redirect sends the user to /login.
        me.clear();
      case SessionEvent.parentPlusRequired:
        final current = router.routerDelegate.currentConfiguration.uri.path;
        if (current != AppRoutes.parentPlus && me.isAuthenticated) {
          unawaited(router.push<void>(AppRoutes.parentPlus));
        }
    }
  });

  return router;
}
