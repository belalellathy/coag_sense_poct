import 'package:auto_route/auto_route.dart';

import '../../features/auth/views/create_account_page.dart';
import '../../features/auth/views/sign_in_page.dart';
import '../../features/monitoring/views/history_page.dart';
import '../../features/monitoring/views/live_monitor_page.dart';
import '../../features/monitoring/views/main_shell_page.dart';

part 'app_router.gr.dart';

/// App navigation graph.
///
/// The auth guard arrives in Phase 2; for now `SignInRoute` is the initial
/// destination.
@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SignInRoute.page, path: '/', initial: true),
    AutoRoute(page: CreateAccountRoute.page, path: '/create-account'),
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
}
