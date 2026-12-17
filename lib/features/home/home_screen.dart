import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategory = 0;
  int _selectedNavigation = 0;

  static const List<_FoodCategory> _categories = <_FoodCategory>[
    _FoodCategory('All', Icons.grid_view_rounded),
    _FoodCategory('Tajines', Icons.soup_kitchen_outlined),
    _FoodCategory('Couscous', Icons.rice_bowl_outlined),
    _FoodCategory('Soups', Icons.ramen_dining_outlined),
    _FoodCategory('Pastries', Icons.bakery_dining_outlined),
    _FoodCategory('Sweets', Icons.cake_outlined),
  ];

  static const List<_Dish> _dishes = <_Dish>[
    _Dish(
      name: 'Lamb & Prune Tajine',
      cook: 'Lalla Fatima',
      price: '38 MAD',
      rating: '4.9',
      time: '45 min',
      tag: 'Traditional',
      image: 'https://images.unsplash.com/photo-1547592180-85f173990554?w=900&auto=format&fit=crop&q=85',
    ),
    _Dish(
      name: 'Friday Couscous',
      cook: 'Lalla Rachida',
      price: '35 MAD',
      rating: '4.8',
      time: '50 min',
      tag: '7 Vegetables',
      image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=900&auto=format&fit=crop&q=85',
    ),
    _Dish(
      name: 'Chicken Pastilla',
      cook: 'Lalla Amina',
      price: '45 MAD',
      rating: '5.0',
      time: '1 h 15 min',
      tag: 'Family recipe',
      image: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=900&auto=format&fit=crop&q=85',
    ),
  ];

  static const List<_Cook> _cooks = <_Cook>[
    _Cook(
      name: 'Youssef',
      area: 'Maarif',
      rating: '4.9',
      image: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=300&auto=format&fit=crop&q=85',
    ),
    _Cook(
      name: 'Lalla Amina',
      area: 'Agdal',
      rating: '5.0',
      image: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=300&auto=format&fit=crop&q=85',
    ),
    _Cook(
      name: 'Salma',
      area: 'Gauthier',
      rating: '4.9',
      image: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300&auto=format&fit=crop&q=85',
    ),
    _Cook(
      name: 'Nadia',
      area: 'Palmier',
      rating: '4.8',
      image: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=300&auto=format&fit=crop&q=85',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: _buildHeader(text, colors),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: _buildSearch(colors, text),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              sliver: SliverToBoxAdapter(
                child: _buildSectionHeading(
                  'Categories',
                  'See all',
                  text,
                  onAction: () {},
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildCategories()),
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              sliver: SliverToBoxAdapter(
                child: _buildSectionHeading(
                  'Fresh today',
                  'View all',
                  text,
                  onAction: () {},
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildDishList()),
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              sliver: SliverToBoxAdapter(
                child: _buildSectionHeading(
                  'Top-rated cooks',
                  'Meet them',
                  text,
                  onAction: () {},
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildCookList()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                120,
              ),
              sliver: SliverToBoxAdapter(child: _buildSeasonalBanner()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(colors, text),
    );
  }

  Widget _buildHeader(TextTheme text, ColorScheme colors) {
    return Row(
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.primary,
            size: 25,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            'Koulfdar',
            style: text.headlineSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFF4EBDD),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: const Color(0xFFE6DCCB)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.location_on_outlined, size: 16, color: colors.primary),
              const SizedBox(width: 4),
              Text(
                'Rabat · Agdal',
                style: text.labelMedium?.copyWith(color: AppColors.charcoal),
              ),
              const SizedBox(width: 3),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearch(ColorScheme colors, TextTheme text) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFB),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: const Color(0xFFE6DDCF)),
      ),
      child: TextField(
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search homemade tajine, couscous...',
          hintStyle: text.bodyMedium?.copyWith(color: AppColors.muted),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
          suffixIcon: IconButton(
            tooltip: 'Filters',
            onPressed: () {},
            icon: const Icon(Icons.tune_rounded, color: AppColors.primary),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildSectionHeading(
    String title,
    String action,
    TextTheme text, {
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: text.titleLarge?.copyWith(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
            child: Text(action, style: text.labelMedium?.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 78,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final _FoodCategory category = _categories[index];
          final bool selected = _selectedCategory == index;

          return InkWell(
            borderRadius: BorderRadius.circular(AppRadii.md),
            onTap: () => setState(() => _selectedCategory = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : const Color(0xFFFFFEFB),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: selected ? AppColors.primary : const Color(0xFFE6DDCF),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    category.icon,
                    size: 22,
                    color: selected ? Colors.white : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category.name,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? Colors.white : AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDishList() {
    return SizedBox(
      height: 290,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _dishes.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (BuildContext context, int index) {
          return _DishCard(dish: _dishes[index]);
        },
      ),
    );
  }

  Widget _buildCookList() {
    return SizedBox(
      height: 126,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _cooks.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.lg),
        itemBuilder: (BuildContext context, int index) {
          final _Cook cook = _cooks[index];
          return SizedBox(
            width: 76,
            child: Column(
              children: <Widget>[
                Container(
                  width: 68,
                  height: 68,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD6C39F), width: 1.5),
                  ),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: cook.image,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppColors.sand),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColors.sand,
                        child: const Icon(Icons.person, color: AppColors.muted),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  cook.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.charcoal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  cook.area,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSeasonalBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFECE5D6),
        borderRadius: BorderRadius.circular(AppRadii.featured),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'A little taste of home',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Discover the recipes your neighbors make with love.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.local_dining_rounded, size: 42, color: AppColors.terracotta),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(ColorScheme colors, TextTheme text) {
    const List<IconData> icons = <IconData>[
      Icons.home_rounded,
      Icons.explore_outlined,
      Icons.shopping_bag_outlined,
      Icons.person_outline_rounded,
    ];
    const List<String> labels = <String>['Home', 'Explore', 'Basket', 'Profile'];

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFEFB),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: const Color(0xFFE9E0D3)),
          boxShadow: AppShadows.floating,
        ),
        child: Row(
          children: List<Widget>.generate(icons.length, (int index) {
            final bool selected = _selectedNavigation == index;
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                onTap: () => setState(() => _selectedNavigation = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFE9EDFF) : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        icons[index],
                        size: 21,
                        color: selected ? AppColors.primary : AppColors.muted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        labels[index],
                        style: text.labelSmall?.copyWith(
                          color: selected ? AppColors.primary : AppColors.muted,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard({required this.dish});

  final _Dish dish;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      width: 174,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFB),
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: AppShadows.card,
        border: Border.all(color: const Color(0xFFECE3D5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              CachedNetworkImage(
                imageUrl: dish.image,
                width: double.infinity,
                height: 142,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 142,
                  color: AppColors.sand,
                  child: const Center(
                    child: Icon(Icons.restaurant_rounded, color: AppColors.muted, size: 30),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 142,
                  color: AppColors.sand,
                  child: const Center(
                    child: Icon(Icons.restaurant_rounded, color: AppColors.muted, size: 30),
                  ),
                ),
              ),
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFEFB),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.star_rounded, color: AppColors.accent, size: 15),
                      const SizedBox(width: 2),
                      Text(dish.rating, style: text.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  dish.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(color: AppColors.charcoal),
                ),
                const SizedBox(height: 2),
                Text(
                  'by ' + dish.cook,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4E4D8),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    dish.tag,
                    style: text.labelSmall?.copyWith(color: const Color(0xFF8E452C)),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Text(
                      dish.price,
                      style: text.titleSmall?.copyWith(
                        color: AppColors.charcoal,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.schedule_rounded, size: 13, color: AppColors.muted),
                    const SizedBox(width: 3),
                    Text(dish.time, style: text.labelSmall?.copyWith(color: AppColors.muted)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodCategory {
  const _FoodCategory(this.name, this.icon);

  final String name;
  final IconData icon;
}

class _Dish {
  const _Dish({
    required this.name,
    required this.cook,
    required this.price,
    required this.rating,
    required this.time,
    required this.tag,
    required this.image,
  });

  final String name;
  final String cook;
  final String price;
  final String rating;
  final String time;
  final String tag;
  final String image;
}

class _Cook {
  const _Cook({
    required this.name,
    required this.area,
    required this.rating,
    required this.image,
  });

  final String name;
  final String area;
  final String rating;
  final String image;
}
