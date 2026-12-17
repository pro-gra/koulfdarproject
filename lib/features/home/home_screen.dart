import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  int _basketCount = 1;
  final Set<int> _favorites = <int>{1};
  final List<_Dish> _dishes = const <_Dish>[
    _Dish('Lamb & Prune Tajine', 'Lalla Fatima', '38 MAD', '4.9', '45 min',
      'Traditional', 'https://images.unsplash.com/photo-1547592180-85f173990554?w=900&auto=format&fit=crop&q=85'),
    _Dish('Friday Couscous', 'Lalla Rachida', '35 MAD', '4.8', '50 min',
      '7 vegetables', 'https://images.unsplash.com/photo-1512621776951-a57141e9f0e0?w=900&auto=format&fit=crop&q=85'),
    _Dish('Chicken Pastilla', 'Lalla Amina', '45 MAD', '5.0', '1 h 15',
      'Family recipe', 'https://images.unsplash.com/photo-1515003197210-e0cd7184f8b5?w=900&auto=format&fit=crop&q=85'),
    _Dish('Harira & Chebakia', 'Nadia Kitchen', '28 MAD', '4.9', '30 min',
      'Homemade', 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=900&auto=format&fit=crop&q=85'),
  ];
  final List<_Cook> _cooks = const <_Cook>[
    _Cook('Lalla Amina', 'Agdal, Rabat', '4.9', '420+', 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=500&auto=format&fit=crop&q=85'),
    _Cook('Lalla Fatima', 'Maarif, Casablanca', '4.9', '280+', 'https://images.unsplash.com/photo-1551836022-d5d88e9218df?w=500&auto=format&fit=crop&q=85'),
    _Cook('Rachida', 'Gauthier, Casablanca', '4.8', '190+', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=85'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _homePage(),
      _explorePage(),
      _basketPage(),
      _favoritesPage(),
      _profilePage(),
    ];
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _homePage() => CustomScrollView(
    physics: const BouncingScrollPhysics(),
    slivers: <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        sliver: SliverToBoxAdapter(child: _header()),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        sliver: SliverToBoxAdapter(child: _searchField()),
      ),
      SliverToBoxAdapter(child: _sectionTitle('Categories', 'See all')),
      SliverToBoxAdapter(child: _categories()),
      SliverToBoxAdapter(child: _sectionTitle('Cooking today near you', 'View all')),
      SliverToBoxAdapter(child: _dishCarousel()),
      SliverToBoxAdapter(child: _sectionTitle('Top-rated home cooks', 'Meet them')),
      SliverToBoxAdapter(child: _cookCarousel()),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        sliver: SliverToBoxAdapter(child: _seasonalCard()),
      ),
      SliverToBoxAdapter(child: _sectionTitle('New this week', 'Explore')),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _compactDishCard(index),
            childCount: _dishes.length,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14,
            childAspectRatio: .72,
          ),
        ),
      ),
    ],
  );

  Widget _header() => Row(children: <Widget>[
    Container(
      width: 42, height: 42,
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14)),
      child: const Icon(Icons.restaurant_menu_rounded, color: Colors.white, size: 24),
    ),
    const SizedBox(width: 10),
    Expanded(child: Text('Koulfdar', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
      color: AppColors.primary, fontWeight: FontWeight.w800, letterSpacing: -.8))),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(30)),
      child: const Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
        SizedBox(width: 4),
        Text('Rabat · Agdal', style: TextStyle(fontSize: 12, color: AppColors.charcoal)),
      ]),
    ),
  ]);

  Widget _searchField() => InkWell(
    onTap: () => setState(() => _tab = 1),
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 52, padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DCCB))),
      child: const Row(children: <Widget>[
        Icon(Icons.search_rounded, color: AppColors.muted),
        SizedBox(width: 10),
        Expanded(child: Text('Search tajine, couscous, cooks...', style: TextStyle(color: AppColors.muted))),
        Icon(Icons.tune_rounded, color: AppColors.primary),
      ]),
    ),
  );

  Widget _sectionTitle(String title, String action) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 23, 20, 12),
    child: Row(children: <Widget>[
      Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800, color: AppColors.charcoal))),
      TextButton(onPressed: () => setState(() => _tab = 1), child: Text(action,
        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))),
    ]),
  );

  Widget _categories() {
    const labels = <String>['All', 'Tajines', 'Couscous', 'Soups', 'Pastries', 'Sweets'];
    const icons = <IconData>[Icons.grid_view_rounded, Icons.soup_kitchen_rounded,
      Icons.rice_bowl_rounded, Icons.ramen_dining_rounded, Icons.bakery_dining_rounded, Icons.cake_rounded];
    return SizedBox(height: 84, child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal,
      itemCount: labels.length, separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (context, i) => Container(
        width: 94, padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: i == 0 ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE9DDCE))),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
          Icon(icons[i], color: i == 0 ? Colors.white : AppColors.primary, size: 23),
          const SizedBox(height: 5),
          Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
              color: i == 0 ? Colors.white : AppColors.charcoal)),
        ]),
      ),
    ));
  }

  Widget _dishCarousel() => SizedBox(height: 292, child: ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal,
    itemCount: _dishes.length, separatorBuilder: (_, __) => const SizedBox(width: 14),
    itemBuilder: (context, i) => _dishCard(i),
  ));

  Widget _dishCard(int index) {
    final d = _dishes[index];
    return InkWell(
      onTap: () => _openDish(index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 218, clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEDE3D6)),
          boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x12000000), blurRadius: 12, offset: Offset(0, 5))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Stack(children: <Widget>[
            _foodImage(d.image, height: 158, width: 218),
            Positioned(top: 10, right: 10, child: _ratingBadge(d.rating)),
            Positioned(top: 8, left: 8, child: _circleAction(
              _favorites.contains(index) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              () => setState(() => _favorites.contains(index) ? _favorites.remove(index) : _favorites.add(index)),
              color: _favorites.contains(index) ? AppColors.primary : AppColors.charcoal)),
          ]),
          Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 0), child: Text(d.name,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.charcoal))),
          Padding(padding: const EdgeInsets.fromLTRB(12, 3, 12, 0), child: Text('by ' + d.cook,
            style: const TextStyle(fontSize: 12, color: AppColors.muted))),
          const Spacer(),
          Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), child: Row(children: <Widget>[
            Text(d.price, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.primary)),
            const Spacer(),
            const Icon(Icons.schedule_rounded, size: 13, color: AppColors.muted),
            const SizedBox(width: 3),
            Text(d.time, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ])),
        ]),
      ),
    );
  }

  Widget _compactDishCard(int index) {
    final d = _dishes[index];
    return InkWell(onTap: () => _openDish(index), borderRadius: BorderRadius.circular(18),
      child: Container(clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDE3D6))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(child: Stack(fit: StackFit.expand, children: <Widget>[
            _foodImage(d.image),
            Positioned(right: 8, top: 8, child: _ratingBadge(d.rating)),
          ])),
          Padding(padding: const EdgeInsets.fromLTRB(10, 9, 10, 0), child: Text(d.name,
            maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
          Padding(padding: const EdgeInsets.fromLTRB(10, 4, 10, 10), child: Text(d.price,
            style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary))),
        ]),
      ),
    );
  }

  Widget _cookCarousel() => SizedBox(height: 128, child: ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal,
    itemCount: _cooks.length, separatorBuilder: (_, __) => const SizedBox(width: 18),
    itemBuilder: (context, i) => InkWell(onTap: () => _openCook(i),
      child: SizedBox(width: 76, child: Column(children: <Widget>[
        Container(width: 70, height: 70, padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.accent, width: 2)),
          child: ClipOval(child: _foodImage(_cooks[i].image))),
        const SizedBox(height: 7),
        Text(_cooks[i].name, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
        Text('★ ' + _cooks[i].rating, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ]))),
  ));

  Widget _seasonalCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: <Color>[Color(0xFFFFE5C5), Color(0xFFFFF2E1)]),
      borderRadius: BorderRadius.circular(22)),
    child: Row(children: <Widget>[
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text('A taste of home', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.charcoal)),
        SizedBox(height: 5),
        Text('Made with love, shared with neighbors.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
      ])),
      Container(width: 54, height: 54, decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: .2),
        borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.local_dining_rounded, color: AppColors.terracotta, size: 30)),
    ]),
  );

  Widget _explorePage() => CustomScrollView(slivers: <Widget>[
    SliverPadding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
      sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text('Explore', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('Find something delicious nearby.', style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 18),
        _searchField(),
        const SizedBox(height: 14),
        Wrap(spacing: 8, children: <Widget>[
          _filterChip('Available today'), _filterChip('Pickup'), _filterChip('Delivery'), _filterChip('4.5+ ★'),
        ]),
      ]))),
    SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(delegate: SliverChildBuilderDelegate(
        (context, i) => _compactDishCard(i), childCount: _dishes.length),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: .72))),
  ]);

  Widget _filterChip(String label) => Chip(label: Text(label),
    backgroundColor: Colors.white, side: const BorderSide(color: Color(0xFFE8DCCB)));

  Widget _basketPage() => ListView(padding: const EdgeInsets.all(20), children: <Widget>[
    const SizedBox(height: 10),
    Text('Your basket', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
    const SizedBox(height: 6),
    const Text('A little homemade happiness.', style: TextStyle(color: AppColors.muted)),
    const SizedBox(height: 24),
    _basketItem(),
    const SizedBox(height: 18),
    _basketItem(second: true),
    const SizedBox(height: 24),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFEDE3D6))),
      child: const Column(children: <Widget>[
        _PriceLine('Subtotal', '83 MAD'), _PriceLine('Delivery', '8 MAD'),
        Divider(height: 24), _PriceLine('Total', '91 MAD', bold: true),
      ])),
    const SizedBox(height: 18),
    SizedBox(height: 54, child: ElevatedButton(
      onPressed: () => _showMessage('Your order request is ready to send.'),
      child: const Text('Continue to order  ·  91 MAD'))),
    const SizedBox(height: 12),
    const Center(child: Text('Cash payment · Confirm with your cook', style: TextStyle(color: AppColors.muted, fontSize: 12))),
  ]);

  Widget _basketItem({bool second = false}) {
    final d = _dishes[second ? 1 : 0];
    return Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFEDE3D6))),
      child: Row(children: <Widget>[
        ClipRRect(borderRadius: BorderRadius.circular(13), child: _foodImage(d.image, width: 78, height: 78)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(d.cook, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 5),
          Text(d.price, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
        ])),
        Row(children: <Widget>[
          IconButton(onPressed: () => setState(() => _basketCount = (_basketCount - 1).clamp(1, 99).toInt()),
            icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary)),
          Text(_basketCount.toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
          IconButton(onPressed: () => setState(() => _basketCount++),
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary)),
        ]),
      ]),
    );
  }

  Widget _favoritesPage() => ListView(padding: const EdgeInsets.all(20), children: <Widget>[
    const SizedBox(height: 10),
    Text('Your favorites', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
    const SizedBox(height: 6),
    const Text('The dishes you want to come back to.', style: TextStyle(color: AppColors.muted)),
    const SizedBox(height: 20),
    for (final i in _favorites) _favoriteRow(i),
    if (_favorites.isEmpty) const Padding(padding: EdgeInsets.only(top: 80),
      child: Center(child: Text('Your saved dishes will appear here.'))),
  ]);

  Widget _favoriteRow(int i) => Padding(padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(onTap: () => _openDish(i), child: Row(children: <Widget>[
      ClipRRect(borderRadius: BorderRadius.circular(14), child: _foodImage(_dishes[i].image, width: 86, height: 86)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(_dishes[i].name, style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(_dishes[i].cook, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        Text(_dishes[i].price, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
      ])),
      IconButton(onPressed: () => setState(() => _favorites.remove(i)),
        icon: const Icon(Icons.favorite, color: AppColors.terracotta)),
    ])));

  Widget _profilePage() => ListView(padding: const EdgeInsets.all(20), children: <Widget>[
    const SizedBox(height: 12),
    Text('My profile', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
    const SizedBox(height: 20),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFEDE3D6))),
      child: Row(children: <Widget>[
        Container(width: 72, height: 72, padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.accent, width: 2)),
          child: ClipOval(child: _foodImage(_cooks[0].image))),
        const SizedBox(width: 14),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('Welcome to Koulfdar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          SizedBox(height: 4), Text('Sign in to manage your orders', style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ])),
        const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
      ])),
    const SizedBox(height: 22),
    _profileOption(Icons.receipt_long_outlined, 'My orders', 'Track your homemade orders'),
    _profileOption(Icons.favorite_border_rounded, 'Favorites', 'Your saved dishes', onTap: () => setState(() => _tab = 3)),
    _profileOption(Icons.storefront_outlined, 'Become a cook', 'Share your recipes with neighbors'),
    _profileOption(Icons.language_rounded, 'Language', 'English · Français · العربية'),
    _profileOption(Icons.notifications_none_rounded, 'Notifications', 'Order updates and messages'),
    _profileOption(Icons.help_outline_rounded, 'Help & support', 'We are here to help'),
    _profileOption(Icons.settings_outlined, 'Settings', 'Privacy and preferences'),
  ]);

  Widget _profileOption(IconData icon, String title, String subtitle, {VoidCallback? onTap}) =>
    ListTile(onTap: onTap ?? () => _showMessage(title + ' will be available soon.'),
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.orangeTint,
        borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: AppColors.primary)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted));

  Widget _bottomBar() {
    const icons = <IconData>[Icons.home_rounded, Icons.explore_outlined,
      Icons.shopping_bag_outlined, Icons.favorite_border_rounded, Icons.person_outline_rounded];
    const labels = <String>['Home', 'Explore', 'Basket', 'Saved', 'Profile'];
    return SafeArea(top: false, child: Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10), padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEDE3D6)),
        boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x18000000), blurRadius: 18, offset: Offset(0, 5))]),
      child: Row(children: List<Widget>.generate(icons.length, (i) => Expanded(
        child: InkWell(onTap: () => setState(() => _tab = i),
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(color: _tab == i ? AppColors.orangeTint : Colors.transparent,
              borderRadius: BorderRadius.circular(20)),
            child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              Icon(icons[i], color: _tab == i ? AppColors.primary : AppColors.muted, size: 21),
              const SizedBox(height: 3),
              Text(labels[i], style: TextStyle(fontSize: 10, fontWeight: _tab == i ? FontWeight.w800 : FontWeight.w500,
                color: _tab == i ? AppColors.primary : AppColors.muted)),
            ]),
          ),
        ),
      ))),
    ));
  }

  Widget _foodImage(String url, {double? width, double? height}) => CachedNetworkImage(
    imageUrl: url, width: width, height: height, fit: BoxFit.cover,
    placeholder: (_, __) => Container(width: width, height: height, color: const Color(0xFFF4E6D5),
      child: const Center(child: Icon(Icons.restaurant_rounded, color: AppColors.terracotta))),
    errorWidget: (_, __, ___) => Container(width: width, height: height, color: const Color(0xFFF4E6D5),
      child: const Center(child: Icon(Icons.restaurant_rounded, color: AppColors.terracotta, size: 30))),
  );

  Widget _ratingBadge(String rating) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(20)),
    child: Text('★ ' + rating, style: const TextStyle(color: AppColors.charcoal, fontSize: 11, fontWeight: FontWeight.w900)),
  );

  Widget _circleAction(IconData icon, VoidCallback onTap, {Color color = AppColors.charcoal}) =>
    Material(color: Colors.white.withValues(alpha: .96), shape: const CircleBorder(),
      child: InkWell(customBorder: const CircleBorder(), onTap: onTap,
        child: SizedBox(width: 34, height: 34, child: Icon(icon, size: 18, color: color))));

  void _openDish(int index) => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => _DishDetailPage(dish: _dishes[index], onOrder: () {
      setState(() { _basketCount++; _tab = 2; });
      Navigator.of(context).pop();
      _showMessage('Added to your basket · بالصحة والعافية');
    }),
  ));

  void _openCook(int index) => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => _CookProfilePage(cook: _cooks[index], dishes: _dishes),
  ));

  void _showMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class _DishDetailPage extends StatelessWidget {
  const _DishDetailPage({required this.dish, required this.onOrder});
  final _Dish dish;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.cream,
    body: CustomScrollView(slivers: <Widget>[
      SliverAppBar(expandedHeight: 350, pinned: true, backgroundColor: AppColors.cream,
        leading: IconButton(onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.charcoal)),
        actions: <Widget>[IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border_rounded, color: AppColors.charcoal))],
        flexibleSpace: FlexibleSpaceBar(background: Padding(
          padding: const EdgeInsets.fromLTRB(14, 95, 14, 12),
          child: ClipRRect(borderRadius: BorderRadius.circular(28),
            child: CachedNetworkImage(imageUrl: dish.image, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(color: AppColors.sand,
                child: const Icon(Icons.restaurant, size: 60, color: AppColors.terracotta))),
        ))),
      ),
      SliverPadding(padding: const EdgeInsets.fromLTRB(22, 18, 22, 120),
        sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(dish.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Row(children: <Widget>[const Icon(Icons.verified, color: AppColors.success, size: 17),
            const SizedBox(width: 5), Text('by ' + dish.cook, style: const TextStyle(color: AppColors.muted))]),
          const SizedBox(height: 14),
          Row(children: <Widget>[const Icon(Icons.star_rounded, color: AppColors.accent),
            Text(' ' + dish.rating + '  ·  128 reviews', style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(), Text(dish.time, style: const TextStyle(color: AppColors.muted))]),
          const SizedBox(height: 22),
          Text(dish.price, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.primary)),
          const SizedBox(height: 20),
          const Text('Made with care, just like home', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('A traditional Moroccan recipe prepared fresh by your neighborhood cook, using carefully selected ingredients and family techniques.',
            style: TextStyle(height: 1.55, color: AppColors.muted)),
          const SizedBox(height: 22),
          const Text('Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 9),
          const Text('Fresh vegetables · Moroccan spices · Olive oil · Seasonal ingredients',
            style: TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 22),
          const Text('Pickup & delivery', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.storefront_outlined, color: AppColors.primary),
            title: Text('Pickup from the cook'), subtitle: Text('Address shared after confirmation')),
        ]))),
    ]),
    bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(16),
      child: SizedBox(height: 54, child: ElevatedButton(onPressed: onOrder,
        child: const Text('Add to basket'))))),
  );
}

class _CookProfilePage extends StatelessWidget {
  const _CookProfilePage({required this.cook, required this.dishes});
  final _Cook cook;
  final List<_Dish> dishes;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.cream,
    body: CustomScrollView(slivers: <Widget>[
      SliverAppBar(expandedHeight: 220, pinned: true, backgroundColor: AppColors.cream,
        leading: IconButton(onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.charcoal)),
        flexibleSpace: FlexibleSpaceBar(background: Stack(fit: StackFit.expand, children: <Widget>[
          Container(color: const Color(0xFFFFE3C5)),
          Positioned(right: -25, top: 20, child: Icon(Icons.spa_rounded, size: 190, color: AppColors.accent.withValues(alpha: .15))),
          const Positioned(left: 22, bottom: 22, child: Text('A kitchen full of love',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: AppColors.charcoal))),
        ])),
      ),
      SliverPadding(padding: const EdgeInsets.all(20), sliver: SliverToBoxAdapter(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Row(children: <Widget>[
            ClipOval(child: CachedNetworkImage(imageUrl: cook.image, width: 82, height: 82, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const Icon(Icons.person, size: 60))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(cook.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              Text('Home cook · ' + cook.area, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 5),
              const Row(children: <Widget>[Icon(Icons.verified, color: AppColors.success, size: 16),
                SizedBox(width: 4), Text('Verified cook', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w700))]),
            ])),
          ]),
          const SizedBox(height: 22),
          Row(children: <Widget>[
            _stat(cook.rating, 'Rating'), _stat(cook.orders, 'Orders'), _stat('<20 min', 'Response'),
          ]),
          const SizedBox(height: 24),
          const Text('About the kitchen', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('Sharing the flavors I grew up with. Every dish is prepared in small batches with fresh ingredients and a lot of love.',
            style: TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 24),
          const Text('Dishes from this kitchen', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          for (final d in dishes.take(3)) ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ClipRRect(borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(imageUrl: d.image, width: 62, height: 62, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(width: 62, height: 62, color: AppColors.sand))),
            title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(d.price, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ]),
      )),
    ]),
  );

  Widget _stat(String value, String label) => Expanded(child: Container(
    margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(color: const Color(0xFFFFEAD6), borderRadius: BorderRadius.circular(15)),
    child: Column(children: <Widget>[Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted))]),
  ));
}

class _PriceLine extends StatelessWidget {
  const _PriceLine(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: <Widget>[
      Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w500))),
      Text(value, style: TextStyle(fontWeight: FontWeight.w900, color: bold ? AppColors.primary : AppColors.charcoal)),
    ]));
}

class _Dish {
  const _Dish(this.name, this.cook, this.price, this.rating, this.time, this.tag, this.image);
  final String name, cook, price, rating, time, tag, image;
}

class _Cook {
  const _Cook(this.name, this.area, this.rating, this.orders, this.image);
  final String name, area, rating, orders, image;
}
