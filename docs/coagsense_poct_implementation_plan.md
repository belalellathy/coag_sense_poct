# CoagSense POCT — Plan (`plan.md`)

## 1. Architecture & Scope
- **Architecture:** Pragmatic **MVC (Model-View-Controller)** paired with the **Service Pattern** and **Repository Pattern**:
  - **Models (`models/`):** Immutable data models (`Equatable`) representing users/profiles, baseline values, PT readings, and view/domain states.
  - **Views (`views/`):** Flutter screens and UI components using `ScreenUtil` (`.w`, `.h`, `.r`, `.sp`), `SafeArea`, and the light theme (`coagsense_poct_design_system.md`), free of direct Firebase calls or business calculations.
  - **Controllers (`controllers/`):** `Cubit` (`flutter_bloc`) controllers with single responsibility—managing screen/UI state, handling user actions, and delegating business logic to `Services` and data access to `Repositories`.
  - **Services (`services/`):** Business logic and calculations (such as `InrCalculatorService`, and clean extension points for future **AI prediction** and an optional **chatbot**).
  - **Repositories (`repositories/`):** Abstract interfaces/contracts and swappable implementations (e.g., Firebase vs. local/mock test data) registered in `get_it`.
- **Error Handling:** `Either<Failure, T>` via `fpdart`.
- **Navigation:** `AutoRoute` with root routing and nested tabs (`LiveMonitorRoute`, `HistoryRoute`).
- **Scope Boundaries:**
  - **Light theme only** (no dark theme, no theme toggle).
  - **Hardware device pairing** (BLE/Wi-Fi/pairing) is deferred.
  - **Future extensibility** is limited to **AI prediction** and an optional **chatbot** via clean `Service` and `Repository` interfaces (no AI UI in early phases).

## 2. Folder Structure
```text
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_dimensions.dart
│   │   ├── app_strings.dart
│   │   ├── coagulation_constants.dart
│   │   └── firebase_paths.dart
│   ├── error/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── router/
│   │   ├── app_router.dart
│   │   └── app_router.gr.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       ├── status_pill.dart
│       └── tabular_text.dart
├── features/
│   ├── auth/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── services/
│   │   └── views/
│   │       ├── sign_in_page.dart
│   │       └── create_account_page.dart
│   └── monitoring/
│       ├── controllers/
│       ├── models/
│       ├── repositories/
│       ├── services/
│       │   └── inr_calculator_service.dart
│       └── views/
│           ├── main_shell_page.dart
│           ├── live_monitor_page.dart
│           └── history_page.dart
├── injection_container.dart
└── main.dart
```

## 3. Firebase & Data Strategy
- **iOS Initialization:** `Firebase.initializeApp()` using manual `ios/Runner/GoogleService-Info.plist` (gitignored, with `ios/Runner/GoogleService-Info.plist.example` tracked). Dynamic `DATABASE_URL` lookup from `Firebase.app().options.databaseURL` for `europe-west1`, failing fast with `FirebaseConfigException` if missing.
- **Profile & Baseline:** One-time `get()` on `users/{uid}/profile` (`Last Lab PT`, `Last Lab INR`, `Taking Anticoagulants`)—no live stream.
- **Live PT Readings:** Realtime `onValue` stream exclusively on `pt_readings/{uid}` (and `pt_readings/{uid}/{readingId}`) for `PT` values.
- **INR Calculation:** Computed app-side in `InrCalculatorService` using centralized constants (`PT_ref`, `ISI`, plausible `PT` bounds, rounding decimals) and returning `Either<Failure, double>`.

## 4. Phases
- **Phase 1 — Foundation, Theme & MVC Setup:** Dependencies, `.gitignore` & secret hygiene, dynamic `DATABASE_URL` Firebase init, centralized constants, `ScreenUtilInit (390x844)`, light `ThemeData`, `InrCalculatorService`, `AutoRoute` setup, placeholder `Views`, `get_it` registration, and unit/widget tests.
- **Phase 2 — Authentication & Profile Baseline (`get()`):** Auth & profile `Repositories` and `Controllers`, `SignInPage`, `CreateAccountPage`, and root `authStateChanges` guard.
- **Phase 3 — Live Monitor (`onValue` & Local INR):** PT reading models & `Repositories` (with swappable Firebase and local/mock implementations), `LiveMonitorController`, and `LiveMonitorPage` (`PT`, `INR`, baseline delta, status card & risk state preview, last 5 readings chart).
- **Phase 4 — History & AI / Chatbot Extension Hooks:** `HistoryController`, `HistoryPage` (`Day` / `Week` / `Month` filters, trend chart, measurement logs), and clean `Service` / `Repository` hooks for future **AI prediction** and optional **chatbot**.
- **Phase 5 — Polish & Verification:** Responsive viewport verification, error & edge-case checks, and final secret/`.gitignore` audit.