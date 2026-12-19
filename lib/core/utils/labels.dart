import 'package:flutter/material.dart';

import '../../data/models/dish.dart';
import '../../data/models/order.dart';
import '../localization/app_localizations.dart';

/// Human-readable, localized names and icons for the app's enums.
extension DishCategoryLabel on DishCategory {
  String label(AppLocalizations l10n) {
    switch (this) {
      case DishCategory.couscous:
        return l10n.catCouscous;
      case DishCategory.tajine:
        return l10n.catTajine;
      case DishCategory.soups:
        return l10n.catSoups;
      case DishCategory.pastries:
        return l10n.catPastries;
      case DishCategory.sweets:
        return l10n.catSweets;
      case DishCategory.drinks:
        return l10n.catDrinks;
      case DishCategory.ready:
        return l10n.catReady;
    }
  }

  IconData get icon {
    switch (this) {
      case DishCategory.couscous:
        return Icons.rice_bowl_rounded;
      case DishCategory.tajine:
        return Icons.soup_kitchen_rounded;
      case DishCategory.soups:
        return Icons.ramen_dining_rounded;
      case DishCategory.pastries:
        return Icons.bakery_dining_rounded;
      case DishCategory.sweets:
        return Icons.cookie_rounded;
      case DishCategory.drinks:
        return Icons.local_cafe_rounded;
      case DishCategory.ready:
        return Icons.lunch_dining_rounded;
    }
  }
}

extension DietaryTagLabel on DietaryTag {
  String label(AppLocalizations l10n) {
    switch (this) {
      case DietaryTag.vegetarian:
        return l10n.tagVegetarian;
      case DietaryTag.vegan:
        return l10n.tagVegan;
      case DietaryTag.nuts:
        return l10n.tagNuts;
      case DietaryTag.gluten:
        return l10n.tagGluten;
      case DietaryTag.dairy:
        return l10n.tagDairy;
      case DietaryTag.eggs:
        return l10n.tagEggs;
      case DietaryTag.spicy:
        return l10n.tagSpicy;
    }
  }

  IconData get icon {
    switch (this) {
      case DietaryTag.vegetarian:
        return Icons.eco_rounded;
      case DietaryTag.vegan:
        return Icons.spa_rounded;
      case DietaryTag.nuts:
        return Icons.grain_rounded;
      case DietaryTag.gluten:
        return Icons.bakery_dining_rounded;
      case DietaryTag.dairy:
        return Icons.water_drop_rounded;
      case DietaryTag.eggs:
        return Icons.egg_alt_rounded;
      case DietaryTag.spicy:
        return Icons.local_fire_department_rounded;
    }
  }

  /// Tags that warn about an allergen rather than describing a diet.
  bool get isAllergen =>
      this == DietaryTag.nuts ||
      this == DietaryTag.gluten ||
      this == DietaryTag.dairy ||
      this == DietaryTag.eggs;
}

extension FulfillmentLabel on Fulfillment {
  String label(AppLocalizations l10n) => this == Fulfillment.pickup
      ? l10n.fulfillPickup
      : l10n.fulfillDelivery;

  IconData get icon => this == Fulfillment.pickup
      ? Icons.storefront_rounded
      : Icons.delivery_dining_rounded;
}

extension OrderStatusLabel on OrderStatus {
  String label(AppLocalizations l10n) {
    switch (this) {
      case OrderStatus.requested:
        return l10n.statusRequested;
      case OrderStatus.accepted:
        return l10n.statusAccepted;
      case OrderStatus.declined:
        return l10n.statusDeclined;
      case OrderStatus.preparing:
        return l10n.statusPreparing;
      case OrderStatus.ready:
        return l10n.statusReady;
      case OrderStatus.completed:
        return l10n.statusCompleted;
      case OrderStatus.cancelledByBuyer:
        return l10n.statusCancelledByBuyer;
      case OrderStatus.cancelledByCook:
        return l10n.statusCancelledByCook;
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatus.requested:
        return Icons.hourglass_top_rounded;
      case OrderStatus.accepted:
        return Icons.thumb_up_alt_rounded;
      case OrderStatus.declined:
        return Icons.block_rounded;
      case OrderStatus.preparing:
        return Icons.soup_kitchen_rounded;
      case OrderStatus.ready:
        return Icons.shopping_bag_rounded;
      case OrderStatus.completed:
        return Icons.check_circle_rounded;
      case OrderStatus.cancelledByBuyer:
      case OrderStatus.cancelledByCook:
        return Icons.cancel_rounded;
    }
  }
}
