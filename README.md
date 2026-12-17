# عايز أحلق · Ayez Ahlaq

An Arabic-first, RTL barber-booking platform built as **one Flutter app for three kinds of users**. On first launch the user picks who they are, and the app loads the matching experience.

| User | What they do |
|------|--------------|
| **Customer** | Find shops, book a haircut (or a home service), pay, rate, follow loyalty rewards, shop from the store |
| **Barber** | Run a shop: bookings, services, working hours, team, attendance, salaries, discounts, store, wallet |
| **Merchant** | Sell wholesale products to barbers: catalog, orders, delivery, team, sales, wallet |

Product brief (Arabic): [docs/PROJECT_BRIEF.md](docs/PROJECT_BRIEF.md)

---

## Tech stack

- **Flutter** 3.47 / **Dart** 3.12
- **State:** `flutter_bloc` (Cubits only)
- **DI:** `get_it`
- **Routing:** `go_router`
- **Networking:** `dio`, every call returns `Either<Failure, T>` (`dartz`)
- **Firebase:** Messaging, Analytics, Crashlytics, Remote Config; **Sentry** for crash reporting
- **Maps and location:** `google_maps_flutter`, `apple_maps_flutter`, `geolocator`, `native_geofence` for auto check-in / check-out
- **Sizing:** `flutter_screenutil`, design size 402 × 874
- **Localization:** `intl_utils` (`lib/l10n/*.arb`), Arabic first, English supported

## Getting started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter pub run intl_utils:generate
```

Run a flavor:

```bash
flutter run --flavor dev  -t lib/main_dev.dart
flutter run --flavor prod -t lib/main_prod.dart
```

| | Dev | Prod |
|---|-----|------|
| Entrypoint | `lib/main_dev.dart` | `lib/main_prod.dart` |
| Bundle / package id | `com.ayezAhlaq.app.dev` | `com.ayezAhlaq.app` |
| API | `https://ayezahlaq.com/ayezAhlaqApi/api/` | `https://ayezahlaq.com/ayezAhlaqProdApi/api/` |
| Firebase project | `ayez-ahlaq-dev` | `ayez-ahlaq` |
| Extras | Chucker + verbose Dio logs | none |

> The macOS target is not set up. Use an iOS simulator, an Android emulator or a device.

## Architecture

Full Clean Architecture per feature. Data flows one way:

```
Screen → Cubit → UseCase → IRepo → Repo → Api → NetworkService
```

```
lib/
  main_dev.dart / main_prod.dart   flavor entrypoints
  app.dart                         MaterialApp.router, theme, l10n, RTL
  core/                            infrastructure: network, DI, routes, theme, cache,
                                   notifications, security, crash reporting, widgets
  shared/                          cross-feature widgets, enums, auth, location
  features/
    customer/  barber/  merchant/  one folder per user type
      <feature>/
        data/          apis/ models/ repos/
        domain/        entities/ repos/ use_cases/
        presentation/  manager/ pages/ widgets/
```

Rules the codebase follows (details in [CLAUDE.md](CLAUDE.md)):

- Depend on abstractions (`IXxxRepo`), never on implementations.
- One class per file, 150 lines per file at most, no comments in code.
- Reuse `lib/core/widgets/` and `lib/shared/` before writing a new widget.
- No hard-coded user-facing strings: use `S.of(context).key` or `S().key`.
- No `NetworkService` calls from a Cubit or a screen.
- Navigation only through `Routes` constants.

## Testing

```bash
flutter test
dart analyze lib test integration_test
```

Integration tests live in `integration_test/` and run on a device or emulator:

```bash
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/<file>.dart -d <device> --flavor dev
```

## Releasing

Version comes from `pubspec.yaml` (`version: x.y.z+build`).

**Android, tester build (Firebase App Distribution):**

```bash
cd android
bundle install
bundle exec fastlane distribute_dev release_notes:"what changed"
```

**Store builds (prod):**

```bash
flutter build ipa       --flavor prod -t lib/main_prod.dart --release
flutter build appbundle --flavor prod -t lib/main_prod.dart --release
```

- iOS: automatic signing; upload the `.ipa` with Transporter.
- Android: signed with the release keystore through `android/key.properties` (not in the repo).

## Notifications

Push notifications go through FCM. The device token is registered with the backend after every login and on token refresh. On iOS, the Firebase project needs a valid APNs authentication key, otherwise FCM answers `Invalid APNs credential` and no iPhone receives anything.
