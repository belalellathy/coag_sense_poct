import 'package:auto_route/auto_route.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/core/router/app_router.dart';
import 'package:coag_sense_poct/core/theme/app_theme.dart';
import 'package:coag_sense_poct/features/auth/controllers/auth_session_controller.dart';
import 'package:coag_sense_poct/features/auth/controllers/create_account_controller.dart';
import 'package:coag_sense_poct/features/auth/controllers/sign_in_controller.dart';
import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:coag_sense_poct/features/auth/models/patient_profile.dart';
import 'package:coag_sense_poct/features/auth/services/auth_formatter.dart';
import 'package:coag_sense_poct/features/auth/services/profile_validation_service.dart';
import 'package:coag_sense_poct/injection_container.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_profile_repository.dart';

class AuthTestHarness {
  const AuthTestHarness({
    required this.authRepository,
    required this.profileRepository,
    required this.session,
    required this.router,
  });

  final FakeAuthRepository authRepository;
  final FakeProfileRepository profileRepository;
  final AuthSessionController session;
  final AppRouter router;
}

/// Pumps the real router, theme and DI graph with fake repositories.
Future<AuthTestHarness> pumpAuthApp(
  WidgetTester tester, {
  AuthUser? initialUser,
  PatientProfile? profile,
  ProfileFailureReason? profileFailure,
  Size size = const Size(390, 844),
}) async {
  await getIt.reset();

  final authRepository = FakeAuthRepository(initialUser: initialUser);
  final profileRepository = FakeProfileRepository(profile: profile);
  if (profileFailure != null) {
    profileRepository.getResult = Left(ProfileFailure(profileFailure));
  }
  final session = AuthSessionController(authRepository, profileRepository);
  final router = AppRouter(session);

  const formatter = AuthFormatter();
  const validation = ProfileValidationService();

  getIt.registerLazySingleton<AuthSessionController>(() => session);
  getIt.registerLazySingleton<AuthFormatter>(() => formatter);
  getIt.registerLazySingleton<ProfileValidationService>(() => validation);
  getIt.registerFactory<SignInController>(
    () => SignInController(authRepository, formatter, validation),
  );
  getIt.registerFactory<CreateAccountController>(
    () => CreateAccountController(
      session: session,
      authRepository: authRepository,
      profileRepository: profileRepository,
      formatter: formatter,
      validation: validation,
    ),
  );

  addTearDown(() async {
    await session.close();
    await authRepository.close();
    await getIt.reset();
  });

  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: router.config(
            reevaluateListenable: ReevaluateListenable.stream(session.stream),
          ),
        );
      },
    ),
  );
  await tester.pump();

  return AuthTestHarness(
    authRepository: authRepository,
    profileRepository: profileRepository,
    session: session,
    router: router,
  );
}
