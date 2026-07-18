# Firebase setup (for fresh clones)

The Firebase **web** config (`lib/core/config/firebase_config.dart`) is committed to
the repo. Its values (`apiKey`, `appId`, `projectId`, …) are **public client
identifiers, not secrets** — this is by design for Firebase clients. The real
security boundary is the Firebase Security Rules on project `loldk-bd348`.

So: **cloning + `flutter pub get` is enough to build and run the web app.** No extra
steps needed for web.

## Native builds (Android / iOS) — generate config per machine

The native config files are **not** committed (they're per-platform and Google
recommends generating them):

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

Generate them with the FlutterFire CLI (needs access to the `loldk-bd348` Firebase
project — ask the project owner to add you):

```bash
# one-time tooling install
dart pub global activate flutterfire_cli
npm install -g firebase-tools

firebase login
cd flutter_app
flutterfire configure --project=loldk-bd348
```

That regenerates `lib/core/config/firebase_config.dart` **and** drops the native
`google-services.json` / `GoogleService-Info.plist` in place.

### Just need google-services.json (no CLI)

1. Firebase console → project `loldk-bd348` → Project settings → Your apps.
2. Pick the Android app (or add one; package name must match
   `android/app/build.gradle.kts` `applicationId`).
3. Download `google-services.json` → put it in `flutter_app/android/app/`.

## If you don't have access to the Firebase project

Point the app at your own Firebase project instead: run
`flutterfire configure --project=<your-project>`, then apply the same Security
Rules from the repo's rules files so the app behaves the same.
