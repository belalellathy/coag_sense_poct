import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';

import 'core/error/exceptions.dart';
import 'core/router/app_router.dart';
import 'features/auth/controllers/auth_session_controller.dart';
import 'features/auth/controllers/create_account_controller.dart';
import 'features/auth/controllers/sign_in_controller.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/firebase_auth_repository.dart';
import 'features/auth/repositories/firebase_profile_repository.dart';
import 'features/auth/repositories/profile_repository.dart';
import 'features/auth/services/auth_formatter.dart';
import 'features/auth/services/profile_validation_service.dart';
import 'features/monitoring/services/inr_calculator_service.dart';

// Layer rules (MVC + Service + Repository):
// - Models (models/): immutable, Equatable, plain data and serialization
//   helpers. No Firebase calls or business logic.
// - Views (views/): Flutter UI only. They use ScreenUtil, SafeArea and the
//   theme. They never call Firebase, never calculate INR, and never touch
//   repositories or services. They talk to controllers only.
// - Controllers (controllers/): Cubit (flutter_bloc), one responsibility each.
//   They hold UI state, handle user actions, and delegate business logic to
//   services and data access to repositories. They never import Firebase.
// - Services (services/): business logic and calculations, pure Dart where
//   possible, no Flutter UI or Firebase imports.
// - Repositories (repositories/): abstract contract plus swappable
//   implementations (Firebase vs local/mock), registered here in get_it.
//   Firebase types and error codes never leave the Firebase implementations.
// - Error handling stays Either<Failure, T> via fpdart.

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
  getIt.registerLazySingleton<InrCalculatorService>(InrCalculatorService.new);

  // ------------------------------------------------------------------ Routing
  getIt.registerLazySingleton<AppRouter>(
    () => AppRouter(getIt<AuthSessionController>()),
  );
}
