import 'package:auto_route/auto_route.dart';
import 'package:flutter/scheduler.dart';

import '../../features/auth/controllers/auth_session_controller.dart';
import '../../features/auth/controllers/auth_session_state.dart';
import '../../features/auth/views/create_account_page.dart';
import '../../features/auth/views/session_error_page.dart';
import '../../features/auth/views/sign_in_page.dart';
import '../../features/auth/views/splash_page.dart';
import '../../features/monitoring/views/history_page.dart';
import '../../features/monitoring/views/live_monitor_page.dart';
import '../../features/monitoring/views/main_shell_page.dart';

part 'app_router.gr.dart';

/// App navigation graph.
///
/// A single global guard reads [AuthSessionController] state and keeps the
/// stack on the destination that matches it. Re-evaluation is driven by the
/// session stream passed to `config(reevaluateListenable: ...)` in `main.dart`.
@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  AppRouter(this._session);

  final AuthSessionController _session;

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, path: '/', initial: true),
    AutoRoute(page: SignInRoute.page, path: '/sign-in'),
    AutoRoute(page: CreateAccountRoute.page, path: '/create-account'),
    AutoRoute(page: SessionErrorRoute.page, path: '/session-error'),
    AutoRoute(
      page: MainShellRoute.page,
      path: '/main',
      children: [
        AutoRoute(
          page: LiveMonitorRoute.page,
          path: 'live-monitor',
          initial: true,
        ),
        AutoRoute(page: HistoryRoute.page, path: 'history'),
      ],
    ),
  ];

  @override
  late final List<AutoRouteGuard> guards = [_AuthGuard(_session)];
}

/// Replaces the stack whenever the current route does not match the session
/// state. This prevents back navigation to auth screens from the shell and
/// resets to Sign In after sign-out.
class _AuthGuard extends AutoRouteGuard {
  _AuthGuard(this._session);

  final AuthSessionController _session;
  bool _redirectScheduled = false;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final state = _session.state;
    if (_isAllowed(resolver.routeName, state)) {
      resolver.next();
      return;
    }

    final destination = _destinationFor(state);
    resolver.next(false);
    if (_redirectScheduled) {
      return;
    }
    _redirectScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _redirectScheduled = false;
      router.replaceAll([destination]);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  bool _isAllowed(String routeName, AuthSessionState state) {
    return switch (state) {
      AuthSessionInitializing() => routeName == SplashRoute.name,
      AuthSessionUnauthenticated() =>
        routeName == SignInRoute.name || routeName == CreateAccountRoute.name,
      AuthSessionProfileRequired() => routeName == CreateAccountRoute.name,
      AuthSessionError() => routeName == SessionErrorRoute.name,
      AuthSessionAuthenticated() =>
        routeName == MainShellRoute.name ||
            routeName == LiveMonitorRoute.name ||
            routeName == HistoryRoute.name,
    };
  }

  PageRouteInfo<void> _destinationFor(AuthSessionState state) {
    return switch (state) {
      AuthSessionInitializing() => const SplashRoute(),
      AuthSessionUnauthenticated() => const SignInRoute(),
      AuthSessionProfileRequired() => const CreateAccountRoute(),
      AuthSessionError() => const SessionErrorRoute(),
      AuthSessionAuthenticated() => const MainShellRoute(),
    };
  }
}
