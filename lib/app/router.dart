import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_motion.dart';
import '../features/auth/login_screen.dart';
import '../features/admin/admin_panel_screen.dart';
import '../features/cook_application/cook_application_screen.dart';
import '../features/cook_application/chef_intro_screen.dart';
import '../features/onboarding/role_welcome_screen.dart';
import '../features/home/home_screen.dart';
import '../features/chef_studio/chef_studio_screen.dart';
import '../features/chef_studio/chef_location_screen.dart';
import '../features/chef_studio/chef_kitchen_profile_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/chat/order_chat_screen.dart';

Page<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.page,
    reverseTransitionDuration: AppMotion.standard,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(parent: animation, curve: AppMotion.enter);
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

/// The marketplace uses its own five-tab buyer/cook shell inside HomeScreen.
/// Detail pages are pushed as full-screen routes from that shell.
final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _page(state, const SplashScreen()),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (context, state) => _page(state, const RoleWelcomeScreen()),
      ),
      GoRoute(
        path: '/chef/intro',
        pageBuilder: (context, state) => _page(state, const ChefIntroScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => _page(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            _page(state, LoginScreen(
              modal: state.extra == true,
              nextRoute: state.uri.queryParameters['next'] == '/cook/apply' ? '/cook/apply' : null,
            )),
      ),
      GoRoute(
        path: '/cook/apply',
        pageBuilder: (context, state) => _page(state, const CookApplicationScreen()),
      ),
      GoRoute(
        path: '/chef/profile',
        pageBuilder: (context, state) => _page(state, const ChefKitchenProfileScreen()),
      ),
      GoRoute(
        path: '/chef/location',
        pageBuilder: (context, state) => _page(state, const ChefLocationScreen()),
      ),
      GoRoute(
        path: '/chef/studio',
        pageBuilder: (context, state) => _page(state, ChefStudioScreen(key: state.pageKey, initialTab: int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0)),
      ),
      GoRoute(
        path: '/chat/:orderId',
        pageBuilder: (context, state) => _page(
          state,
          OrderChatScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) => _page(state, const AdminPanelScreen()),
      ),
      GoRoute(
        path: '/b/home',
        pageBuilder: (context, state) => _page(state, const HomeScreen()),
      ),
    ],
  );
});
