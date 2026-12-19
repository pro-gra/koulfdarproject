# Changelog

## 0.2.0 (design foundation)

Added
- Design system: warm Moroccan palette (light and dark), script-aware typography (Fraunces for Latin, IBM Plex Sans Arabic), spacing, radii, shadow and motion tokens.
- Moroccan visuals drawn in code: zellige star pattern, horseshoe-arch mask, ornament divider, logo mark and wordmark.
- Data layer: immutable models, trilingual mock data (12 cooks, 40 dishes, reviews, orders, earnings), catalog repository interface.
- Riverpod state: session, cart, orders, favorites, search and filters, cook studio.
- Shared widgets: buttons, inputs (phone, OTP, search), chips, category tiles, ratings, price and quantity, images with fallback, cook avatar, dish/cook cards, skeletons, empty and error states, floating nav bar, order timeline, toast/sheet/dialog helpers.
- English, French and Darija strings.

Not yet built
- Router and all screens (buyer and cook), component gallery.

Notes
- Not compiled in CI yet. Run `flutter pub get`, `flutter gen-l10n`, `flutter analyze`.
