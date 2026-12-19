import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../data/models/order.dart';
import '../../data/providers/orders_providers.dart';

/// Tab scaffold for the buyer: Home, Explore, Orders, Saved, Profile.
class BuyerShell extends ConsumerWidget {
  const BuyerShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final int active = ref
        .watch(buyerOrdersProvider)
        .where((Order o) => o.status.isActive)
        .length;

    return Scaffold(
      body: shell,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: shell.currentIndex,
        onTap: (int i) => shell.goBranch(
          i,
          initialLocation: i == shell.currentIndex,
        ),
        items: <NavItemData>[
          NavItemData(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: l10n.navHome,
          ),
          NavItemData(
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
            label: l10n.navSearch,
          ),
          NavItemData(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: l10n.navOrders,
            badge: active,
          ),
          NavItemData(
            icon: Icons.favorite_border_rounded,
            activeIcon: Icons.favorite_rounded,
            label: l10n.navSaved,
          ),
          NavItemData(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

/// Tab scaffold for the cook: Today, Orders, Dishes, Earnings, Profile.
class CookShell extends ConsumerWidget {
  const CookShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final int waiting = ref
        .watch(cookOrdersProvider)
        .where((Order o) => o.status == OrderStatus.requested)
        .length;

    return Scaffold(
      body: shell,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: shell.currentIndex,
        onTap: (int i) => shell.goBranch(
          i,
          initialLocation: i == shell.currentIndex,
        ),
        items: <NavItemData>[
          NavItemData(
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
            label: l10n.navToday,
          ),
          NavItemData(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: l10n.navOrders,
            badge: waiting,
          ),
          NavItemData(
            icon: Icons.restaurant_menu_outlined,
            activeIcon: Icons.restaurant_menu_rounded,
            label: l10n.navDishes,
          ),
          NavItemData(
            icon: Icons.insights_outlined,
            activeIcon: Icons.insights_rounded,
            label: l10n.navEarnings,
          ),
          NavItemData(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
