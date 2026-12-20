# Koulfdar

Koulfdar is a Moroccan neighborhood marketplace for homemade food. Buyers can browse as guests or create an account with Firebase Phone Authentication. Approved home cooks can publish menus and receive buyer orders.

## Buyer experience

- First-run onboarding with guest browsing or phone sign-in / account creation.
- Firebase SMS OTP and Google sign-in on Android and Web.
- User profile creation and session restoration through Firebase Auth and Firestore.
- Published dishes and cook profiles loaded from Firestore only. No seeded demo cooks, dishes, reviews, orders, or favorites are inserted into the app.
- Search, category and dietary filters, dish details, cook profiles, basket, pickup/delivery selection, and Firestore order requests.
- Account-scoped order history, order status updates, ratings, and saved dishes.
- Profile settings and a separate cook application flow.

## Cook experience

- A signed-in buyer can apply to become a cook from Profile.
- Cook applications are stored at `cookApplications/{uid}` with a `pending` status.
- Applications must be reviewed by an administrator before the account can enter the cook studio or become publicly discoverable.
- New dishes are saved as pending and are not publicly discoverable until an administrator approves them.
- Approved cooks can create/edit/pause their own dishes, pause/resume their kitchen, receive orders, advance order statuses, and see earnings calculated from completed orders.
- Cook records and menus are not automatically published by submitting an application.

## Location and radius

- Buyers can use their device's current location or save named delivery addresses.
- The search radius is adjustable from 1 to 50 km and is saved to the user's Firestore profile.
- When device coordinates are available, public cooks are filtered by the distance between the buyer's coordinates and the cook's Firestore coordinates.
- Manually typed street addresses are saved as text; address geocoding is not integrated yet. Use current location for coordinate-based radius filtering.
- Public cook documents need a Firestore `GeoPoint` field named `location` (or numeric `latitude` and `longitude` fields).

## Firestore collections and publishing

The app expects these collections:

- `users/{uid}`: buyer profile, phone number, active role, default address, and radius preference.
- `users/{uid}/addresses/{addressId}`: saved addresses and optional GeoPoint.
- `users/{uid}/favorites/{dishId}` and `users/{uid}/favoriteCooks/{cookId}`: saved items.
- `cookApplications/{uid}`: cook application submitted by the user.
- `cooks/{uid}`: approved cook profile. The document ID must equal the Firebase Auth UID.
- `dishes/{dishId}`: cook-owned menu entries.
- `reviews/{reviewId}`: public reviews.
- `orders/{orderId}`: buyer/cook order records.

### Approving the first cook

The in-app admin console is available at `/admin` to accounts with the Firebase custom claim `admin: true`. It includes marketplace overview, chef application review, chef records, dish moderation, orders, and user lists. The console cannot grant itself admin access.

1. Open `/admin` and choose **Approve & publish chef** on the application.
2. The console updates `cookApplications/{uid}`, `users/{uid}`, and creates `cooks/{uid}`. It seeds the localized name, neighborhood, and bio from the application; the chef can complete their remaining profile details.
   - `isApproved: true`
   - `isPublished: true`
   - `name: { en, fr, ar }`
   - `neighborhood: { en, fr, ar }`
   - `bio: { en, fr, ar }`
   - `avatarUrl: "https://..."`
   - `location: GeoPoint(latitude, longitude)`
   - `offersDelivery: true/false`
   - `deliveryFee: number`
   - `isPaused: false`
3. The cook can refresh their status in Profile and open the cook studio.
4. Chef-created dishes start with `status: "pending"`. An administrator must approve each dish in Admin → Dishes before it appears in public discovery.

Dish fields used by the app include `cookId`, localized `title`, `description`, and `ingredients` maps, `photos` (URL array), `price`, `portions`, `category` (enum name), `tags` (enum-name array), `availableToday`, `quantityLeft`, `prepMinutes`, `isActive`, and `status`.

## Firebase setup

- Firebase project: `koulfdar-ac4e5`.
- Enable Phone and Google as sign-in providers in Firebase Authentication.
- Add `localhost` to Authentication authorized domains for local Web testing.
- Create the Firestore database and enable Firebase Storage if you plan to add uploaded photos.
- Deploy the repository's Firestore rules after reviewing the administrator custom-claim policy:

```powershell
firebase deploy --only firestore:rules --project koulfdar-ac4e5
```

- Android Firebase configuration is included. Add the debug SHA-1/SHA-256 fingerprints in Firebase Project Settings.
- iOS still needs its own Firebase app registration and `GoogleService-Info.plist` configuration.

## Current boundaries

Firebase phone authentication, user profiles, cook applications, published catalog reads, address/radius preferences, favorites, cook menu writes, kitchen pause state, and order lifecycle persistence are connected.

Payment processing, delivery dispatch/tracking, push notifications, address geocoding for typed addresses, image-picker/Storage uploads, an in-app admin approval console, and iOS Firebase setup are not implemented yet. These are intentionally not simulated with fake records.

## Run locally

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d chrome
```

## Main development branch

The active development branch is `koulfdar-main`, based on the original architecture commit `39ad016`. Existing feature and backup branches are preserved.

## Image attribution

The buyer home hero uses “Moroccan tajine.jpg” by Yanygin Maxim (Gekseek), sourced from Wikimedia Commons:

https://commons.wikimedia.org/wiki/File:Moroccan_tajine.jpg

Licensed under Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0):

https://creativecommons.org/licenses/by-sa/4.0/

The photograph is loaded from Wikimedia Commons at runtime. If it is adapted or redistributed as part of this project, the same or a compatible share-alike licence and attribution must be retained.

## Administrator bootstrap

1. Create/sign in to the account that should own the admin panel.
2. In Firebase Console → Authentication → Users, copy that account's UID.
3. Create a service-account key from Google Cloud Console for the `koulfdar-ac4e5` project. Store it outside the repository; never commit or share it.
4. In PowerShell, from the repository root:

```powershell
cd admin-tools
npm install
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\secure\koulfdar-ac4e5-admin.json"
npm run set-admin -- YOUR_FIREBASE_AUTH_UID
```

5. Sign out of Koulfdar and sign in again. Open Profile → Admin panel.

The script uses the Firebase Admin SDK and preserves existing custom claims. Only run it with a trusted service-account key. Firestore rules use `request.auth.token.admin == true`; deploy the updated rules before using the console:

```powershell
firebase deploy --only firestore:rules --project koulfdar-ac4e5
```

Google sign-in also requires the Google provider enabled in Firebase Authentication. Keep the Android SHA-1/SHA-256 fingerprints registered in Firebase Project Settings. Web sign-in requires the app domain (and `localhost` during development) to be authorized.
