import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_state_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategory = 0;
  bool _availableToday = true;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 18, AppSpacing.pageHorizontal, 0,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(Icons.restaurant_rounded,
                          color: Colors.white, size: 25),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(AppConfig.appName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 22, fontWeight: FontWeight.w800,
                              )),
                          Text(l10n.appTagline,
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () {},
                      icon: const Icon(Icons.notifications_none_rounded),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 26, AppSpacing.pageHorizontal, 0,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.location_on_outlined,
                        color: AppColors.primary, size: 19),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(l10n.locationLabel,
                          style: theme.textTheme.titleMedium),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        color: theme.colorScheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 20, AppSpacing.pageHorizontal, 0,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(l10n.welcomeTitle,
                    style: theme.textTheme.headlineLarge),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 10, AppSpacing.pageHorizontal, 0,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(l10n.welcomeBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    )),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 22, AppSpacing.pageHorizontal, 0,
              ),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'Filters',
                      onPressed: () {},
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 14, AppSpacing.pageHorizontal, 0,
              ),
              sliver: SliverToBoxAdapter(
                child: FilterChip(
                  selected: _availableToday,
                  onSelected: (bool value) =>
                      setState(() => _availableToday = value),
                  avatar: const Icon(Icons.today_rounded, size: 18),
                  label: Text(l10n.todaySelection),
                  showCheckmark: false,
                  side: BorderSide.none,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  selectedColor: theme.colorScheme.primaryContainer,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 28, AppSpacing.pageHorizontal, 12,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(l10n.categories,
                    style: theme.textTheme.titleLarge),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.pageHorizontal,
                  ),
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    _categoryChip(context, 'Tout', 0),
                    _categoryChip(context, 'Tajines', 1),
                    _categoryChip(context, 'Couscous', 2),
                    _categoryChip(context, 'Pâtisseries', 3),
                    _categoryChip(context, 'Healthy', 4),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 28, AppSpacing.pageHorizontal, 14,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(l10n.nearYou,
                          style: theme.textTheme.titleLarge),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text(l10n.seeAll),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageHorizontal, 0, AppSpacing.pageHorizontal, 30,
              ),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.soup_kitchen_rounded,
                            size: 32, color: AppColors.primary),
                      ),
                      const SizedBox(height: 14),
                      Text(l10n.demoSectionTitle,
                          style: theme.textTheme.titleLarge,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(l10n.demoSectionBody,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          )),
                      const SizedBox(height: 12),
                      const AppEmptyView(
                        title: 'No dishes yet',
                        message: 'Nearby cook listings will appear here when the marketplace is connected.',
                        icon: Icons.restaurant_menu_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (int index) {
          const List<String> routes = <String>[
            '/', '/favorites', '/orders', '/profile',
          ];
          if (index != 0) context.go(routes[index]);
        },
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded),
            label: l10n.favorites,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: l10n.orders,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(BuildContext context, String label, int index) {
    final bool selected = _selectedCategory == index;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedCategory = index),
        showCheckmark: false,
        selectedColor: AppColors.primary.withValues(alpha: 0.14),
        side: BorderSide(
          color: selected ? AppColors.primary : Theme.of(context).dividerColor,
        ),
      ),
    );
  }
}