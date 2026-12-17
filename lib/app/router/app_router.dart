import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import 'route_names.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      name: RouteNames.home,
      builder: (BuildContext context, GoRouterState state) =>
          const HomeScreen(),
    ),
    GoRoute(
      path: '/favorites',
      name: RouteNames.favorites,
      builder: (BuildContext context, GoRouterState state) =>
          const SimpleDestinationScreen(
        title: 'Favorites',
        icon: Icons.favorite_outline_rounded,
      ),
    ),
    GoRoute(
      path: '/orders',
      name: RouteNames.orders,
      builder: (BuildContext context, GoRouterState state) =>
          const SimpleDestinationScreen(
        title: 'My orders',
        icon: Icons.receipt_long_outlined,
      ),
    ),
    GoRoute(
      path: '/profile',
      name: RouteNames.profile,
      builder: (BuildContext context, GoRouterState state) =>
          const ProfileScreen(),
    ),
  ],
);

class SimpleDestinationScreen extends StatelessWidget {
  const SimpleDestinationScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}