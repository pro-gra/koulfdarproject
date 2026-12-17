# Koulfdar

Koulfdar is a neighborhood marketplace for homemade food in Morocco. Home cooks publish dishes, nearby buyers request pickup or delivery, and trust is built through cook verification and reviews tied to completed orders.

## Current build status

The current branch is focused on the frontend experience and uses local in-memory demo data only:
- Moroccan dishes, cooks, prices, ratings and food photography
- Marketplace home, category discovery, search and dish details
- Favorites, cart, demo checkout and demo order history
- Cook dashboard preview
- Responsive Flutter layout and bottom navigation

No real order, account, payment, message, or customer data is submitted or persisted. Firebase initialization is disabled in the current app entry point.

## Run locally

Requirements: Flutter stable with Dart 3.9 or newer.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Firebase isolation — important

Koulfdar must use a **separate Firebase project** from Location Andalous. Do not reuse the Location Andalous Firebase project, its app registrations, Firestore database, Storage bucket, or Firebase configuration files.

A dedicated Firebase project for Koulfdar has not been selected or configured yet. The repository intentionally has no default Firebase CLI project alias, and AppConfig.firebaseProjectId is set to NOT_CONFIGURED. Do not run Firebase deploy commands until a dedicated Koulfdar project is created and explicitly selected.

When the backend phase begins:
1. Create a new Firebase project dedicated to Koulfdar.
2. Register separate Koulfdar Android, iOS and Web apps inside that new project.
3. Generate fresh FlutterFire options from those Koulfdar app registrations.
4. Add a Koulfdar-only Firebase CLI project alias and set the project ID in AppConfig.
5. Configure Auth, Firestore, Storage, Functions, Messaging, App Check and emulators only in the new Koulfdar project.
6. Test all rules and Functions against the Koulfdar emulators before deployment.

The existing Location Andalous Firebase project and its data must remain untouched.

## Product defaults

- App name: Koulfdar
- Initial launch city: Casablanca (configurable)
- Currency: MAD
- Default language: French
- Supported languages: Arabic (Darija), French and English
- Public cook URL format: https://koulfdar.ma/c/{slug}

## Security and privacy principles

- Never put service-account credentials or private API secrets in Flutter assets or source code.
- Enforce authorization with Firebase Security Rules, Authentication, App Check and trusted Cloud Functions once the dedicated backend is created.
- Public cook locations must be approximate; never publish a home address.
- Exact buyer delivery details must only be available to the cook after accepting an order.
- Client-side demo state is not a production order system.
