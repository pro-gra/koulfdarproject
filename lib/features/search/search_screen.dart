import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/utils/labels.dart';
import '../../core/utils/localized_text.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/inputs.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/skeletons.dart';
import '../../core/widgets/states.dart';
import '../../data/models/dish.dart';
import '../../data/providers/catalog_providers.dart';
import '../../data/providers/favorites_providers.dart';
import '../../data/providers/search_providers.dart';
import '../../data/repositories/catalog_repository.dart';
import 'filter_sheet.dart';

const List<LocalizedText> _popular = <LocalizedText>[
  LocalizedText('Couscous', 'Couscous', 'كسكس'),
  LocalizedText('Pastilla', 'Pastilla', 'بسطيلة'),
  LocalizedText('Harira', 'Harira', 'حريرة'),
  LocalizedText('Msemen', 'Msemen', 'مسمن'),
  LocalizedText('Chebakia', 'Chebakia', 'شباكية'),
];

/// Explore tab: search box, filters, sort and results.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller =
      TextEditingController(text: ref.read(searchQueryProvider));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    ref.read(searchQueryProvider.notifier).set(value);
    setState(() {});
  }

  void _resetAll() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).set('');
    ref.read(searchFiltersProvider.notifier).reset();
    ref.read(searchFiltersProvider.notifier).setCategory(null);
    setState(() {});
  }

  Future<void> _showSort() {
    return showAppSheet<void>(
      context,
      builder: (BuildContext ctx) => const _SortSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final SearchFilters filters = ref.watch(searchFiltersProvider);
    final String query = ref.watch(searchQueryProvider);
    final AsyncValue<Catalog> catalog = ref.watch(catalogProvider);
    final Set<String> favorites = ref.watch(favoriteDishesProvider);
    final bool landing = query.trim().isEmpty && filters.activeCount == 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.gutter,
                12,
                8,
                0,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: SearchField(
                      controller: _controller,
                      hint: l10n.searchHint,
                      onChanged: _setQuery,
                      onSubmitted: (String v) =>
                          ref.read(recentSearchesProvider.notifier).add(v),
                      trailing: _controller.text.isEmpty
                          ? null
                          : AppIconButton(
                              icon: Icons.close_rounded,
                              semanticLabel: l10n.searchClear,
                              filled: false,
                              onPressed: () {
                                _controller.clear();
                                _setQuery('');
                              },
                            ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AppIconButton(
                    icon: Icons.tune_rounded,
                    semanticLabel: l10n.filterTitle,
                    badge: filters.activeCount,
                    onPressed: () => showFilterSheet(context),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              child: Row(
                children: <Widget>[
                  AppChip(
                    label: l10n.catAll,
                    selected: filters.category == null,
                    onTap: () => ref
                        .read(searchFiltersProvider.notifier)
                        .setCategory(null),
                  ),
                  for (final DishCategory c in DishCategory.values) ...<Widget>[
                    const SizedBox(width: 8),
                    AppChip(
                      label: c.label(l10n),
                      icon: c.icon,
                      selected: filters.category == c,
                      onTap: () => ref
                          .read(searchFiltersProvider.notifier)
                          .setCategory(c),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: catalog.when(
                loading: () => ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.gutter),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 5,
                  separatorBuilder: (BuildContext c, int i) =>
                      const SizedBox(height: 12),
                  itemBuilder: (BuildContext c, int i) =>
                      const DishRowSkeleton(),
                ),
                error: (Object e, StackTrace s) => ErrorState(
                  onRetry: () => ref.invalidate(catalogProvider),
                ),
                data: (Catalog c) {
                  final List<Dish> results = searchDishes(
                    c,
                    query,
                    filters,
                    Localizations.localeOf(context),
                  );
                  if (results.isEmpty) {
                    return EmptyState(
                      title: l10n.searchEmptyTitle,
                      message: l10n.searchEmptyBody,
                      actionLabel: l10n.searchResetFilters,
                      onAction: _resetAll,
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      4,
                      AppSpacing.gutter,
                      24,
                    ),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: <Widget>[
                      if (landing) ..._landing(context),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              l10n.searchResults(results.length.toString()),
                              style: context.text.titleSmall?.copyWith(
                                color: context.mutedColor,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _showSort,
                            icon: const Icon(Icons.swap_vert_rounded, size: 20),
                            label: Text(l10n.searchSort),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      for (int i = 0; i < results.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Appear(
                            index: i,
                            child: _ResultRow(
                              dish: results[i],
                              catalog: c,
                              favorite: favorites.contains(results[i].id),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _landing(BuildContext context) {
    final l10n = context.l10n;
    final List<String> recent = ref.watch(recentSearchesProvider);

    return <Widget>[
      if (recent.isNotEmpty) ...<Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(l10n.searchRecent, style: context.text.titleSmall),
            ),
            TextButton(
              onPressed: () => ref.read(recentSearchesProvider.notifier).clear(),
              child: Text(l10n.searchClear),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (final String q in recent)
              AppChip(
                label: q,
                icon: Icons.history_rounded,
                selected: false,
                onTap: () {
                  _controller.text = q;
                  _setQuery(q);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(l10n.searchPopular, style: context.text.titleSmall),
      ),
      Wrap(
        spacing: 8,
        children: <Widget>[
          for (final LocalizedText p in _popular)
            AppChip(
              label: context.tr(p),
              icon: Icons.local_fire_department_rounded,
              selected: false,
              onTap: () {
                final String q = context.tr(p);
                _controller.text = q;
                ref.read(recentSearchesProvider.notifier).add(q);
                _setQuery(q);
              },
            ),
        ],
      ),
      const SizedBox(height: 16),
    ];
  }
}

class _ResultRow extends ConsumerWidget {
  const _ResultRow({
    required this.dish,
    required this.catalog,
    required this.favorite,
  });

  final Dish dish;
  final Catalog catalog;
  final bool favorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String tag = 'search-${dish.id}';
    return DishRowCard(
      dish: dish,
      cook: catalog.cook(dish.cookId),
      heroTag: tag,
      onTap: () => context.push('/dish/${dish.id}', extra: tag),
      trailing: FavoriteButton(
        active: favorite,
        onImage: false,
        onTap: () => ref.read(favoriteDishesProvider.notifier).toggle(dish.id),
      ),
    );
  }
}

class _SortSheet extends ConsumerWidget {
  const _SortSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final SearchFilters filters = ref.watch(searchFiltersProvider);
    final Map<SortMode, String> labels = <SortMode, String>{
      SortMode.recommended: l10n.sortRecommended,
      SortMode.ratingHigh: l10n.sortRating,
      SortMode.priceLow: l10n.sortPriceLow,
      SortMode.priceHigh: l10n.sortPriceHigh,
      SortMode.nearest: l10n.sortNearest,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        0,
        AppSpacing.gutter,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.sortTitle, style: context.text.headlineSmall),
          const SizedBox(height: 8),
          for (final MapEntry<SortMode, String> e in labels.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minVerticalPadding: 14,
              title: Text(e.value, style: context.text.titleSmall),
              trailing: filters.sort == e.key
                  ? Icon(
                      Icons.check_circle_rounded,
                      color: context.scheme.primary,
                    )
                  : null,
              onTap: () {
                ref
                    .read(searchFiltersProvider.notifier)
                    .set(filters.copyWith(sort: e.key));
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
