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

- `users/{uid}/profile` — the seven profile keys only: `fullName`, `email`,
  `age`, `gender`, `lastLabPt`, `lastLabInr`, `takingAnticoagulants`.
- `pt_readings/{uid}` — placeholder for Phase 3.

### Realtime Database security rules

`database.rules.json` at the repository root holds the database rules. The file
is not secret and is tracked in git. Publish it **manually**: Firebase Console →
Realtime Database → Rules → paste the file contents → Publish. No Firebase CLI
is required.

The rules grant each signed-in user read and write access only to their own
`users/{uid}` node, limit the profile to the seven keys, and validate the same
bounds the app uses (age 18–120, PT 5–120 seconds, INR 0.5–10, full name 1–100
characters, the three allowed gender values). The email key is capped at 254
characters in the rules; the app validates the email format instead of a length.

`pt_readings` write access for the hardware device is a placeholder. Revisit it
when device pairing is designed.

## Getting started

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

This repository currently contains Phase 2 (authentication, patient profile
baseline and the auth-guarded navigation shell). Live readings, history and
device pairing are not implemented yet.
