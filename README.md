# Koulfdar

Koulfdar is a Moroccan neighborhood marketplace where home cooks share homemade food
with nearby buyers. This repository is being built as a frontend-first Flutter application.

## Frontend-only boundary

The current build is intentionally frontend-only. Screens will consume repository
interfaces, with mock data implementations used during development. No Firebase SDK,
Firebase configuration, backend calls, or deployment is part of this phase.

**Do not connect this project to the Location Andalous Firebase project.** If a backend
is ever introduced, Koulfdar must use a separately created Firebase project and fresh
app registrations. No Firebase setup is needed to build or run the frontend.

## Requirements

- Flutter stable 3.35 or newer
- Dart 3.9 or newer
- Android Studio or an Android device/emulator

## Run

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

For Android, select an emulator or connected device in Flutter/Android Studio. The
project can also be run on Chrome for quick layout checks.

## Product defaults

- Initial city: Casablanca (configurable)
- Currency: MAD
- Locales: Arabic-script Darija (ar), French (fr), English (en)
- Default locale: French
- RTL: enabled for Arabic

## Build sequence

0. Foundation: folder structure, dependencies, lint rules, design specification.
1. Theme, design tokens, typography, motion, and localization.
2. Zellige painter, arch clipper, ornamental divider, and wordmark.
3. Reusable component library and component gallery.
4. Mock data, domain entities, and repository interfaces.
5. Splash, onboarding, mock phone/OTP flow, and app shell.
6. Buyer home, search, and filters.
7. Dish detail, cook profile, and hero transitions.
8. Cart, order request, success, order history, detail, and rating.
9. Favorites and profile/settings.
10. Cook onboarding and cook workspace.
11. Accessibility, RTL, motion, loading/empty/error, and visual polish.

See [the folder structure](docs/architecture/folder-structure.md) and
[the design spec](docs/architecture/design-spec.md).
