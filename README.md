# DishDiary

DishDiary is a Flutter recipe discovery and cooking app. It uses Firebase
Authentication and Cloud Firestore for accounts, community recipes, and
favorites, with a built-in sample catalog available for browsing.

## Run the app

```shell
flutter pub get
flutter run
```

Firebase platform configuration is in `lib/firebase_options.dart` and the
Android Firebase config is in `android/app/google-services.json`. Enable the
Email/Password provider in Firebase Authentication and deploy `firestore.rules`
to the configured Firebase project.

New recipes are saved as pending submissions and are visible to their creator
until an administrator approves them. Sample recipes are read-only and are not
written to Firestore. Recipe photos are added as HTTPS image URLs; this project
does not currently configure image uploads.

## Checks

```shell
flutter analyze
flutter test
```

The Firebase rules/auth emulator tests are in `firestore-tests`. Start the Auth
and Firestore emulators on ports 9099 and 8080, then run `npm test` from that
directory.
