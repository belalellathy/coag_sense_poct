import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import 'core/error/exceptions.dart';
import 'core/router/app_router.dart';
import 'core/utils/reading_formatter.dart';
import 'features/auth/controllers/auth_session_controller.dart';
import 'features/auth/controllers/create_account_controller.dart';
import 'features/auth/controllers/sign_in_controller.dart';
import 'features/auth/models/auth_user.dart';
import 'features/auth/models/patient_profile.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/firebase_auth_repository.dart';
import 'features/auth/repositories/firebase_profile_repository.dart';
import 'features/auth/repositories/profile_repository.dart';
import 'features/auth/services/auth_formatter.dart';
import 'features/auth/services/profile_validation_service.dart';
import 'features/monitoring/controllers/history_controller.dart';
import 'features/monitoring/controllers/live_monitor_controller.dart';
import 'features/monitoring/repositories/connection_status_repository.dart';
import 'features/monitoring/repositories/firebase_connection_status_repository.dart';
import 'features/monitoring/repositories/firebase_pt_reading_repository.dart';
import 'features/monitoring/repositories/mock_connection_status_repository.dart';
import 'features/monitoring/repositories/mock_pt_reading_repository.dart';
import 'features/monitoring/repositories/mock_readings_store.dart';
import 'features/monitoring/repositories/pt_reading_repository.dart';
import 'features/monitoring/services/baseline_delta_service.dart';
import 'features/monitoring/services/coagulation_evaluator_service.dart';
import 'features/monitoring/services/greeting_service.dart';
import 'features/monitoring/services/history_chart_service.dart';
import 'features/monitoring/services/history_entry_service.dart';
import 'features/monitoring/services/history_range_service.dart';
import 'features/monitoring/services/inr_calculator_service.dart';
import 'features/monitoring/services/insights_service.dart';
import 'features/monitoring/services/reading_processing_service.dart';

// Layer rules (MVC + Service + Repository):
// - Models (models/): immutable, Equatable, plain data and serialization
//   helpers. No Firebase calls or business logic.
// - Views (views/): Flutter UI only. They use ScreenUtil, SafeArea and the
//   theme. They never call Firebase, never calculate INR, and never touch
//   repositories or services. They talk to controllers only.
// - Controllers (controllers/): Cubit (flutter_bloc), one responsibility each.
//   They hold UI state, handle user actions, and delegate business logic to
//   services and data access to repositories. They never import Firebase.
//   The readings mock-or-Firebase choice is made here, in one place, and
//   release builds always use Firebase.
//   HistoryController is created from the signed-in AuthUser and
//   PatientProfile held by AuthSessionController. Insights and chatbot hooks
//   are contracts only: NoopInsightsService is registered, ChatbotRepository
//   is not registered.
// - Services (services/): business logic and calculations, pure Dart where
//   possible, no Flutter UI or Firebase imports.
// - Repositories (repositories/): abstract contract plus swappable
//   implementations (Firebase vs local/mock), registered here in get_it.
//   Firebase types and error codes never leave the Firebase implementations.
// - Error handling stays Either<Failure, T> via fpdart.

/// The one env flag that selects simulated readings.
const bool useMockReadingsFlag = bool.fromEnvironment(
  'USE_MOCK_READINGS',
  defaultValue: false,
);

/// The single mock-or-Firebase decision for readings.
///
/// Simulated readings are used only when the flag is true and the build is not
/// a release build. Release always uses Firebase.
bool resolveUseMockReadings({
  required bool isReleaseMode,
  bool flag = useMockReadingsFlag,
}) => !isReleaseMode && flag;

/// Service locator for the app.
final GetIt getIt = GetIt.instance;

/// Registers this phase's dependencies. Call after `Firebase.initializeApp()`.
///
/// Each feature should add its own `init<Feature>Dependencies()` function here
/// as the app grows.
Future<void> initDependencies() async {
  final app = Firebase.app();

  // ---------------------------------------------------------------- Firebase
  final databaseUrl = app.options.databaseURL;
  if (databaseUrl == null || databaseUrl.isEmpty) {
    throw const FirebaseConfigException(
      'The DATABASE_URL is missing from ios/Runner/GoogleService-Info.plist.\n\n'
      'Re-download GoogleService-Info.plist from Firebase Console > Project '
      'settings after creating the Realtime Database in europe-west1, then add '
      'the updated file to the Runner target in Xcode.',
    );
  }

  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseDatabase>(
    () => FirebaseDatabase.instanceFor(app: app, databaseURL: databaseUrl),
  );

  // -------------------------------------------------------------------- Auth
  getIt.registerLazySingleton<AuthRepository>(
    () => FirebaseAuthRepository(getIt<FirebaseAuth>()),
  );
  getIt.registerLazySingleton<ProfileRepository>(
    () => FirebaseProfileRepository(getIt<FirebaseDatabase>()),
  );
  getIt.registerLazySingleton<ProfileValidationService>(
    () => const ProfileValidationService(),
  );
  getIt.registerLazySingleton<AuthFormatter>(() => const AuthFormatter());

  getIt.registerLazySingleton<AuthSessionController>(
    () => AuthSessionController(
      getIt<AuthRepository>(),
      getIt<ProfileRepository>(),
    ),
  );
  getIt.registerFactory<SignInController>(
    () => SignInController(
      getIt<AuthRepository>(),
      getIt<AuthFormatter>(),
      getIt<ProfileValidationService>(),
    ),
  );
  getIt.registerFactory<CreateAccountController>(
    () => CreateAccountController(
      session: getIt<AuthSessionController>(),
      authRepository: getIt<AuthRepository>(),
      profileRepository: getIt<ProfileRepository>(),
      formatter: getIt<AuthFormatter>(),
      validation: getIt<ProfileValidationService>(),
    ),
  );

  // --------------------------------------------------------------- Monitoring
  final useMockReadings = resolveUseMockReadings(isReleaseMode: kReleaseMode);

  getIt.registerLazySingleton<InrCalculatorService>(InrCalculatorService.new);
  getIt.registerLazySingleton<ReadingProcessingService>(
    () => const ReadingProcessingService(),
  );
  getIt.registerLazySingleton<CoagulationEvaluatorService>(
    () => const CoagulationEvaluatorService(),
  );
  getIt.registerLazySingleton<BaselineDeltaService>(
    () => const BaselineDeltaService(),
  );
  getIt.registerLazySingleton<GreetingService>(GreetingService.new);
  getIt.registerLazySingleton<ReadingFormatter>(() => const ReadingFormatter());
  getIt.registerLazySingleton<HistoryRangeService>(() => HistoryRangeService());
  getIt.registerLazySingleton<HistoryEntryService>(
    () => HistoryEntryService(
      calculator: getIt<InrCalculatorService>(),
      evaluator: getIt<CoagulationEvaluatorService>(),
    ),
  );
  getIt.registerLazySingleton<HistoryChartService>(
    () => HistoryChartService(formatter: getIt<ReadingFormatter>()),
  );
  getIt.registerLazySingleton<InsightsService>(
    () => const NoopInsightsService(),
  );

  if (useMockReadings) {
    getIt.registerLazySingleton<MockReadingsStore>(MockReadingsStore.new);
    getIt.registerLazySingleton<PtReadingRepository>(
      () => MockPtReadingRepository(store: getIt<MockReadingsStore>()),
    );
    getIt.registerLazySingleton<ConnectionStatusRepository>(
      MockConnectionStatusRepository.new,
    );
  } else {
    getIt.registerLazySingleton<PtReadingRepository>(
      () => FirebasePtReadingRepository(getIt<FirebaseDatabase>()),
    );
    getIt.registerLazySingleton<ConnectionStatusRepository>(
      () => FirebaseConnectionStatusRepository(getIt<FirebaseDatabase>()),
    );
  }

  getIt.registerFactoryParam<LiveMonitorController, AuthUser, PatientProfile>(
    (user, profile) => LiveMonitorController(
      user: user,
      profile: profile,
      readingRepository: getIt<PtReadingRepository>(),
      connectionRepository: getIt<ConnectionStatusRepository>(),
      processingService: getIt<ReadingProcessingService>(),
      evaluatorService: getIt<CoagulationEvaluatorService>(),
      deltaService: getIt<BaselineDeltaService>(),
      greetingService: getIt<GreetingService>(),
      isSimulatedReadings: useMockReadings,
    ),
  );
  getIt.registerFactoryParam<HistoryController, AuthUser, PatientProfile>(
    (user, profile) => HistoryController(
      user: user,
      profile: profile,
      readingRepository: getIt<PtReadingRepository>(),
      connectionRepository: getIt<ConnectionStatusRepository>(),
      entryService: getIt<HistoryEntryService>(),
      chartService: getIt<HistoryChartService>(),
      rangeService: getIt<HistoryRangeService>(),
      insightsService: getIt<InsightsService>(),
    ),
  );

  // ------------------------------------------------------------------ Routing
  getIt.registerLazySingleton<AppRouter>(
    () => AppRouter(getIt<AuthSessionController>()),
  );
}
