import 'package:flutter/foundation.dart';

import '../../core/utils/localized_text.dart';

enum DishCategory { couscous, tajine, soups, pastries, sweets, drinks, ready }

enum DietaryTag { vegetarian, vegan, nuts, gluten, dairy, eggs, spicy }

/// How a cook offers a dish: every day, on set weekdays, or pre-order only.
enum AvailabilityMode { daily, weekly, preorder }

@immutable
class Dish {
  const Dish({
    required this.id,
    required this.cookId,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.photos,
    required this.price,
    required this.portions,
    required this.category,
    this.tags = const <DietaryTag>{},
    this.availableToday = true,
    this.quantityLeft = 10,
    this.prepMinutes = 45,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.isActive = true,
    this.moderationStatus = 'available',
    this.isNew = false,
    this.mode = AvailabilityMode.daily,
    this.days = const <int>{1, 2, 3, 4, 5, 6, 7},
  });

  final String id;
  final String cookId;
  final LocalizedText title;
  final LocalizedText description;
  final LocalizedText ingredients;

  /// Image URLs. The first one is the cover.
  final List<String> photos;

  /// Price in MAD (whole dirhams).
  final int price;
  final int portions;
  final DishCategory category;
  final Set<DietaryTag> tags;
  final bool availableToday;
  final int quantityLeft;
  final int prepMinutes;
  final double ratingAvg;
  final int ratingCount;
  final bool isActive;
  final String moderationStatus;
  final bool isNew;
  final AvailabilityMode mode;

  /// Weekdays the dish is offered, using [DateTime.monday]..[DateTime.sunday].
  final Set<int> days;

  String get cover => photos.isEmpty ? '' : photos.first;

  bool get soldOut => quantityLeft <= 0;

  Dish copyWith({
    String? id,
    String? cookId,
    LocalizedText? title,
    LocalizedText? description,
    LocalizedText? ingredients,
    List<String>? photos,
    int? price,
    int? portions,
    DishCategory? category,
    Set<DietaryTag>? tags,
    bool? availableToday,
    int? quantityLeft,
    int? prepMinutes,
    double? ratingAvg,
    int? ratingCount,
    bool? isActive,
    String? moderationStatus,
    bool? isNew,
    AvailabilityMode? mode,
    Set<int>? days,
  }) {
    return Dish(
      id: id ?? this.id,
      cookId: cookId ?? this.cookId,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      photos: photos ?? this.photos,
      price: price ?? this.price,
      portions: portions ?? this.portions,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      availableToday: availableToday ?? this.availableToday,
      quantityLeft: quantityLeft ?? this.quantityLeft,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      isActive: isActive ?? this.isActive,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      isNew: isNew ?? this.isNew,
      mode: mode ?? this.mode,
      days: days ?? this.days,
    );
  }
}
