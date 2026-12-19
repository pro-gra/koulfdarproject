import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dish.dart';
import '../models/order.dart';
import '../repositories/catalog_repository.dart';

enum SortMode { recommended, ratingHigh, priceLow, priceHigh, nearest }

@immutable
class SearchFilters {
  const SearchFilters({
    this.category,
    this.maxPrice = 120,
    this.fulfillment,
    this.tags = const <DietaryTag>{},
    this.minRating = 0,
    this.availableToday = false,
    this.sort = SortMode.recommended,
  });

  static const int priceCeiling = 120;

  final DishCategory? category;
  final int maxPrice;

  /// null = both pickup and delivery.
  final Fulfillment? fulfillment;

  /// Dietary tags a dish must carry (e.g. vegetarian).
  final Set<DietaryTag> tags;
  final double minRating;
  final bool availableToday;
  final SortMode sort;

  /// Number of active filters, for the badge on the filter button.
  int get activeCount =>
      (category != null ? 1 : 0) +
      (maxPrice < priceCeiling ? 1 : 0) +
      (fulfillment != null ? 1 : 0) +
      (tags.isNotEmpty ? 1 : 0) +
      (minRating > 0 ? 1 : 0) +
      (availableToday ? 1 : 0);

  SearchFilters copyWith({
    Object? category = _keep,
    int? maxPrice,
    Object? fulfillment = _keep,
    Set<DietaryTag>? tags,
    double? minRating,
    bool? availableToday,
    SortMode? sort,
  }) {
    return SearchFilters(
      category: identical(category, _keep)
          ? this.category
          : category as DishCategory?,
      maxPrice: maxPrice ?? this.maxPrice,
      fulfillment: identical(fulfillment, _keep)
          ? this.fulfillment
          : fulfillment as Fulfillment?,
      tags: tags ?? this.tags,
      minRating: minRating ?? this.minRating,
      availableToday: availableToday ?? this.availableToday,
      sort: sort ?? this.sort,
    );
  }
}

const Object _keep = Object();

final NotifierProvider<SearchFiltersController, SearchFilters>
    searchFiltersProvider =
    NotifierProvider<SearchFiltersController, SearchFilters>(
  SearchFiltersController.new,
);

class SearchFiltersController extends Notifier<SearchFilters> {
  @override
  SearchFilters build() => const SearchFilters();

  void set(SearchFilters filters) => state = filters;

  void setCategory(DishCategory? category) {
    state = state.copyWith(category: category);
  }

  void reset() => state = SearchFilters(sort: state.sort);
}

final NotifierProvider<SearchQueryController, String> searchQueryProvider =
    NotifierProvider<SearchQueryController, String>(
  SearchQueryController.new,
);

class SearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final NotifierProvider<RecentSearchesController, List<String>>
    recentSearchesProvider =
    NotifierProvider<RecentSearchesController, List<String>>(
  RecentSearchesController.new,
);

class RecentSearchesController extends Notifier<List<String>> {
  @override
  List<String> build() => <String>['Couscous', 'Msemen', 'Harira'];

  void add(String query) {
    final String q = query.trim();
    if (q.isEmpty) {
      return;
    }
    state = <String>[
      q,
      ...state.where((String s) => s.toLowerCase() != q.toLowerCase()),
    ].take(6).toList();
  }

  void clear() => state = <String>[];
}

/// Applies the text query and filters to the catalog, then sorts.
List<Dish> searchDishes(
  Catalog catalog,
  String query,
  SearchFilters f,
  Locale locale,
) {
  final String q = query.trim().toLowerCase();
  final List<Dish> out = catalog.dishes.where((Dish d) {
    if (!d.isActive) {
      return false;
    }
    if (f.category != null && d.category != f.category) {
      return false;
    }
    if (d.price > f.maxPrice) {
      return false;
    }
    if (f.minRating > 0 && d.ratingAvg < f.minRating) {
      return false;
    }
    if (f.availableToday && (!d.availableToday || d.soldOut)) {
      return false;
    }
    if (f.tags.isNotEmpty && !d.tags.containsAll(f.tags)) {
      return false;
    }
    if (f.fulfillment == Fulfillment.delivery) {
      final bool delivers = catalog.cook(d.cookId)?.offersDelivery ?? false;
      if (!delivers) {
        return false;
      }
    }
    if (q.isNotEmpty) {
      final String cookName =
          catalog.cook(d.cookId)?.name.of(locale).toLowerCase() ?? '';
      final String hay = <String>[
        d.title.en,
        d.title.fr,
        d.title.ar,
        d.ingredients.en,
        cookName,
      ].join(' ').toLowerCase();
      if (!hay.contains(q)) {
        return false;
      }
    }
    return true;
  }).toList();

  switch (f.sort) {
    case SortMode.recommended:
      out.sort((Dish a, Dish b) =>
          (b.ratingAvg * 100 + b.ratingCount / 10)
              .compareTo(a.ratingAvg * 100 + a.ratingCount / 10));
    case SortMode.ratingHigh:
      out.sort((Dish a, Dish b) => b.ratingAvg.compareTo(a.ratingAvg));
    case SortMode.priceLow:
      out.sort((Dish a, Dish b) => a.price.compareTo(b.price));
    case SortMode.priceHigh:
      out.sort((Dish a, Dish b) => b.price.compareTo(a.price));
    case SortMode.nearest:
      out.sort((Dish a, Dish b) {
        final double da = catalog.cook(a.cookId)?.distanceKm ?? 99;
        final double db = catalog.cook(b.cookId)?.distanceKm ?? 99;
        return da.compareTo(db);
      });
  }
  return out;
}
