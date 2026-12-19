import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_motion.dart';
import '../core/widgets/states.dart';
import '../features/auth/login_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/search/search_screen.dart';
import '../features/shell/app_shells.dart';
import '../features/splash/splash_screen.dart';

/// Soft fade + short upward slide for pushed screens. Hero flights still work.
Page<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.page,
    reverseTransitionDuration: AppMotion.standard,
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondary,
      Widget child,
    ) {
      final Animation<double> curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.enter,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Temporary stand-in for screens that are still being built.
class _Soon extends StatelessWidget {
  const _Soon();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: EmptyState(
          title: 'Coming next',
          message: 'This screen is being built.',
        ),
      ),
    );
  }
}

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        pageBuilder: (BuildContext c, GoRouterState s) =>
            _page(s, const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (BuildContext c, GoRouterState s) =>
            _page(s, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (BuildContext c, GoRouterState s) =>
            _page(s, LoginScreen(modal: s.extra == true)),
      ),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext c, GoRouterState s, StatefulNavigationShell shell) =>
            BuyerShell(shell: shell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/b/home',
                builder: (BuildContext c, GoRouterState s) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/b/search',
                builder: (BuildContext c, GoRouterState s) =>
                    const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/b/orders',
                builder: (BuildContext c, GoRouterState s) => const _Soon(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/b/saved',
                builder: (BuildContext c, GoRouterState s) => const _Soon(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/b/profile',
                builder: (BuildContext c, GoRouterState s) => const _Soon(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
