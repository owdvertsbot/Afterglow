import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/presentation/title_tracking_screen.dart';
import '../../design_system/tokens/afterglow_motion.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/watchlist/presentation/watchlist_screen.dart';
import '../shell/afterglow_navigation_shell.dart';
import '../showcase/design_system_showcase_screen.dart';

CustomTransitionPage<void> _buildCinemaPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: AfterglowMotion.durationStandard,
    reverseTransitionDuration: AfterglowMotion.durationFast,
    child: child,
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget pageChild,
        ) {
          final CurvedAnimation curved = CurvedAnimation(
            parent: animation,
            curve: AfterglowMotion.curveStandard,
            reverseCurve: AfterglowMotion.curveExit,
          );
          if (AfterglowMotion.isReducedMotion(context)) {
            return FadeTransition(opacity: curved, child: pageChild);
          }
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: pageChild,
            ),
          );
        },
  );
}

/// Builds a fresh [GoRouter] configured for Afterglow's 4-tab navigation shell
/// plus `/profile`, `/work/:workId`, and `/design-studio` routes.
GoRouter createAfterglowRouter({String initialLocation = '/'}) {
  final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'afterglowRoot',
  );

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    routes: <RouteBase>[
      StatefulShellRoute(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) {
              return AfterglowNavigationShell(navigationShell: navigationShell);
            },
        navigatorContainerBuilder:
            (
              BuildContext context,
              StatefulNavigationShell navigationShell,
              List<Widget> children,
            ) {
              return IndexedStack(
                index: navigationShell.currentIndex,
                children: <Widget>[
                  for (int i = 0; i < children.length; i++)
                    HeroMode(
                      enabled: i == navigationShell.currentIndex,
                      child: TickerMode(
                        enabled: i == navigationShell.currentIndex,
                        child: children[i],
                      ),
                    ),
                ],
              );
            },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (BuildContext context, GoRouterState state) =>
                    const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/search',
                builder: (BuildContext context, GoRouterState state) {
                  final String query = state.uri.queryParameters['q'] ?? '';
                  return SearchScreen(initialQuery: query);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/watchlist',
                builder: (BuildContext context, GoRouterState state) =>
                    const WatchlistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/library',
                builder: (BuildContext context, GoRouterState state) =>
                    const LibraryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/work/:workId',
        pageBuilder: (BuildContext context, GoRouterState state) {
          final String workId = state.pathParameters['workId'] ?? '';
          return _buildCinemaPage(
            key: state.pageKey,
            child: TitleTrackingScreen(workId: workId),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/profile',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildCinemaPage(
            key: state.pageKey,
            child: const ProfileScreen(),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/design-studio',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return _buildCinemaPage(
            key: state.pageKey,
            child: Scaffold(
              appBar: AppBar(title: const Text('Design System Showcase')),
              body: const DesignSystemShowcaseScreen(),
            ),
          );
        },
      ),
    ],
  );
}

final Provider<GoRouter> afterglowRouterProvider = Provider<GoRouter>((
  Ref ref,
) {
  final GoRouter router = createAfterglowRouter();
  ref.onDispose(router.dispose);
  return router;
});
