# Final Project

Flutter mobile client for Final Project. The initial app uses a feature-first
Clean Architecture layout, Riverpod for state management, `go_router` for
navigation, Freezed for immutable models, and Firebase Authentication.
At startup, an animated Optio splash screen waits for session restoration
before routing to sign-in or the authenticated home screen.

## Requirements

- Flutter stable and Dart 3.11 or newer
- Android Studio or Xcode for the corresponding mobile platform
- A Firebase project with Email/Password authentication enabled

## Install and run

```powershell
flutter pub get
dart run build_runner build
flutter gen-l10n
flutter test
flutter run
```

Without Firebase settings the app still starts and the authentication screens
remain available, but requests return a configuration error. Supply the public
Firebase app options at build time:

```powershell
flutter run `
  --dart-define=FIREBASE_API_KEY=AIzaSyCbmyGtYE7kmB9nPlR8Xw8IzpMlqUZumjU `
  --dart-define=FIREBASE_PROJECT_ID=optio-77fd5 `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=299647568567 `
  --dart-define=FIREBASE_ANDROID_APP_ID=299647568567:android:2f2d4ac8cfa859a5d6db32
```

Replace each placeholder with the matching value from your Firebase Android
app configuration. The iOS app ID is only needed when running on iOS.

These Firebase client settings are not service-account credentials; never put
private keys or service-account files in the Flutter app.

## Project layout

```text
lib/
  core/             # App configuration, Firebase bootstrap, routing and theme
  features/dashboard/
    presentation/   # Financial overview and budget alerts
  features/auth/
    data/           # Firebase adapter
    domain/         # Auth contract, user entity and input validation
    presentation/   # Screens, widgets and Riverpod providers
  features/finance/
    data/            # Encrypted local repository
    domain/          # Accounts, categories, transactions and budgets
    presentation/    # Finance screens, forms and providers
  l10n/             # Spanish and English ARB translations
test/               # Widget and unit tests
```

Finance records are stored encrypted on-device and scoped to the signed-in
user. The repository boundary is ready for future synchronization, which is not
implemented yet.
