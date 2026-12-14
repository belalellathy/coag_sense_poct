# CoagSense POCT

Point-of-Care PT/INR & Impedance Monitor — a Flutter + Firebase clinical companion for a handheld PT/INR coagulation reader.

## Firebase setup

1. In the [Firebase Console](https://console.firebase.google.com/), open the project for this app and add (or select) the iOS app with bundle ID `com.example.coagSensePoct`.
2. Download `GoogleService-Info.plist` from **Project settings > Your apps**.
3. Place the file at `ios/Runner/GoogleService-Info.plist`. It is git-ignored and must never be committed — `ios/Runner/GoogleService-Info.plist.example` documents the expected keys.
4. In Xcode, open `ios/Runner.xcworkspace`, select the **Runner** target, and add the plist to the app under **Build Phases > Copy Bundle Resources** (and, in the File Inspector, **Target Membership: Runner**). The project file in this repository already links it; repeat this step if you regenerate the Xcode project.
5. If the Realtime Database (region `europe-west1`) was created **after** the plist was downloaded, re-download the plist so it contains the `DATABASE_URL` key. The app reads that key at startup and shows a configuration error screen when it is missing.

The app initializes with `Firebase.initializeApp()` and does not use a generated `lib/firebase_options.dart`. Android is not configured in this phase.

### Realtime Database structure

- `users/{uid}/profile`
- `pt_readings/{uid}`

## Getting started

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

This repository currently contains Phase 1 (foundation, theme, navigation, INR service) only.
