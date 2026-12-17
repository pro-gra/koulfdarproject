# Koulfdar

Koulfdar is a neighborhood marketplace for homemade food in Morocco. Home cooks publish dishes, nearby buyers request pickup or cook-delivered orders, and trust is built through cook verification and reviews tied to completed orders.

## Project setup

### Requirements

- Flutter stable (Dart 3.9 or newer)
- Android Studio and Android SDK
- Node.js 22 LTS
- Firebase CLI
- FlutterFire CLI

### Install Flutter dependencies

```powershell
flutter pub get
```

### Run Android development flavor

```powershell
flutter run --flavor dev -t lib/main_dev.dart --dart-define=APP_ENV=development
```

### Run Android production flavor

```powershell
flutter run --flavor prod -t lib/main_prod.dart --dart-define=APP_ENV=production
```

### Build Android production bundle

```powershell
flutter build appbundle --release --flavor prod -t lib/main_prod.dart --dart-define=APP_ENV=production
```

## Firebase project arrangement

Koulfdar currently shares the existing Firebase project `locationandalous` with the Location Andalous application, as requested. The Firebase project ID is configured in `lib/app/config/app_config.dart`.

**Important:** the Web app ID and JavaScript configuration previously supplied belong to the Location Andalous Web registration. Do not copy that app registration into Koulfdar. Register separate Koulfdar Android, iOS, and Web apps inside the existing `locationandalous` Firebase project. Register the Android development flavor separately using its `.dev` application ID.

The two applications share project-level services, quotas, billing, Authentication and the Firestore database. Firestore and Storage security rules are project-wide, not per-app. Koulfdar data must therefore be isolated by collection and Storage path, and rules must preserve Location Andalous access. The Koulfdar Storage namespace will be `koulfdar/`.

### Firebase CLI

```powershell
npm install --global firebase-tools
dart pub global activate flutterfire_cli
firebase login
firebase use locationandalous
```

After registering the Koulfdar platform apps in Firebase Console, generate the Flutter options for the registered Koulfdar apps:

```powershell
flutterfire configure --project=locationandalous --platforms=android,ios,web
```

Review the selected Firebase app registrations carefully before accepting the generated configuration. Do not select the existing Location Andalous Web app for Koulfdar.

## Firebase Console checklist

- [ ] Register a Koulfdar Android app with application ID `com.koulfdarproject.koulfdarproject`.
- [ ] Register the Android development app with application ID `com.koulfdarproject.koulfdarproject.dev`.
- [ ] Register a Koulfdar iOS app with bundle ID `com.koulfdarproject.koulfdarproject`.
- [ ] Register a Koulfdar Web app; do not reuse the Location Andalous Web app ID.
- [ ] Enable Phone and Anonymous providers in Authentication.
- [ ] Enable Firestore and Storage in the existing project.
- [ ] Enable Cloud Messaging, Crashlytics, Analytics, Cloud Functions and App Check as the corresponding steps are implemented.
- [ ] Add SHA-1 and SHA-256 fingerprints for both Android application IDs to their Firebase app registrations.
- [ ] Configure Play Integrity for Android App Check before production release.
- [ ] Configure Apple App Attest or DeviceCheck for iOS App Check before production release.
- [ ] Configure Android App Links for `koulfdar.ma` with the production SHA-256 signing certificate in `assetlinks.json`.
- [ ] Configure the iOS Associated Domains entitlement and host `apple-app-site-association` at the domain root.
- [ ] Confirm the domain `koulfdar.ma` is under your control before enabling production cook links.
- [ ] Enable Firebase Emulator Suite for local Auth, Firestore, Functions and Storage testing.

### Android signing fingerprints

For the local debug keystore on Windows:

```powershell
keytool -list -v -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android -keypass android
```

Add the SHA-1 and SHA-256 values to the matching Android app in Firebase Console. The Play App Signing certificate fingerprints must also be added after Play Console creates the app signing key.

## Environments

Android has `dev` and `prod` product flavors. Both currently target the shared Firebase project because Koulfdar and Location Andalous are intentionally sharing one Firebase project. These flavors separate Android package IDs and app labels; they do **not** provide backend data isolation. Do not treat the dev flavor as a production-safe staging backend.

## Product defaults

- App name: Koulfdar
- Initial launch city: Casablanca (configurable)
- Currency: MAD
- Default language: French
- Supported languages: Arabic (Darija), French and English
- Public cook URL format: `https://koulfdar.ma/c/{slug}`

## Security and privacy notes

- Never put service-account credentials or private API secrets in Flutter assets or source code.
- Firebase client configuration is not an authorization boundary. Enforce access with Security Rules, Authentication, App Check and trusted Cloud Functions.
- Public cook locations are approximate; never publish a home address.
- Exact buyer delivery details must only be available to the cook after accepting the order.
- Firestore rules are shared across apps in the same Firebase project. Changes must be reviewed for regressions to Location Andalous.
