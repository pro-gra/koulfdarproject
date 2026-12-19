# Koulfdar

Koulfdar is a Moroccan neighborhood marketplace for homemade food. This Flutter app is built around two roles: people ordering food from nearby home cooks, and cooks managing their menus and incoming orders.

## Product experience

### Buyer
- Splash, onboarding, phone sign-in demo, and guest browsing.
- Home discovery with Moroccan food categories, dishes, cooks, and seasonal content.
- Explore with text search, category and dietary filters, price/rating filters, and sorting.
- Dish detail and cook profile pages.
- Single-cook basket, pickup/delivery selection, notes, and order requests.
- Order history and order status details.
- Saved dishes and profile preferences.

### Cook
- Switchable buyer/cook role after the demo cook application flow.
- Kitchen dashboard with order and menu metrics.
- Incoming order list and order status progression.
- Create, edit, activate, and remove menu dishes.
- Earnings summary and weekly chart.

### Location discovery
- Buyers can choose a saved address or add a delivery address.
- The discovery radius defaults to 5 km and can be adjusted from 1–10 km.
- Nearby cooks and search results are filtered against the selected radius.
- The current catalog uses demo distance values. Production geospatial discovery still needs real cook coordinates, address geocoding, and a location permission/service integration before it can claim precise distance-from-address results.

## Tech
- Flutter / Dart
- Riverpod state management
- GoRouter navigation
- Mock repository layer for catalog data
- English, French, and Arabic localization
- Light and dark themes

## Run locally

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

The project currently uses mock repositories and in-memory state. Authentication, persistence, payments, maps/geocoding, push notifications, and a production backend are not connected yet.

## Main development branch

The clean development branch is `koulfdar-main`, based on the original architecture commit `39ad016`. Existing branches are preserved while this branch is validated.


## Image attribution

The buyer home hero uses “Moroccan tajine.jpg” by Yanygin Maxim (Gekseek), sourced from Wikimedia Commons:
https://commons.wikimedia.org/wiki/File:Moroccan_tajine.jpg

Licensed under Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0):
https://creativecommons.org/licenses/by-sa/4.0/

The photograph is loaded from Wikimedia Commons at runtime. If it is adapted or redistributed as part of this project, the same or a compatible share-alike licence and attribution must be retained.
