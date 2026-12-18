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
import 'package:coag_sense_poct/features/monitoring/controllers/history_controller.dart';
import 'package:coag_sense_poct/features/monitoring/controllers/live_monitor_controller.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:coag_sense_poct/features/monitoring/services/baseline_delta_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/coagulation_evaluator_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/greeting_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_chart_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_entry_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_range_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/insights_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/reading_processing_service.dart';
import 'package:coag_sense_poct/injection_container.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_connection_status_repository.dart';
import '../fakes/fake_profile_repository.dart';
import '../fakes/fake_pt_reading_repository.dart';
import '../fakes/test_readings.dart';

class AuthTestHarness {
  const AuthTestHarness({
    required this.authRepository,
    required this.profileRepository,
    required this.readingRepository,
    required this.connectionRepository,
    required this.session,
    required this.router,
  });

  final FakeAuthRepository authRepository;
  final FakeProfileRepository profileRepository;
  final FakePtReadingRepository readingRepository;
  final FakeConnectionStatusRepository connectionRepository;
  final AuthSessionController session;
  final AppRouter router;
}

/// Pumps the real router, theme and DI graph with fake repositories.
Future<AuthTestHarness> pumpAuthApp(
  WidgetTester tester, {
  AuthUser? initialUser,
  PatientProfile? profile,
  ProfileFailureReason? profileFailure,
  List<PtReading> readings = const [],
  bool connected = true,
  bool isSimulatedReadings = false,
  FakePtReadingRepository? readingRepository,
  FakeConnectionStatusRepository? connectionRepository,
  InsightsService? insightsService,
  Size size = const Size(390, 844),
}) async {
  await getIt.reset();

  final authRepository = FakeAuthRepository(initialUser: initialUser);
  final profileRepository = FakeProfileRepository(profile: profile);
  if (profileFailure != null) {
    profileRepository.getResult = Left(ProfileFailure(profileFailure));
  }
  final readingsRepository =
      readingRepository ?? FakePtReadingRepository(initialReadings: readings);
  final connectionsRepository =
      connectionRepository ??
      FakeConnectionStatusRepository(connected: connected);
  final session = AuthSessionController(authRepository, profileRepository);
  final router = AppRouter(session);

  const formatter = AuthFormatter();
  const validation = ProfileValidationService();
  const processing = ReadingProcessingService();
  const evaluator = CoagulationEvaluatorService();
  const deltas = BaselineDeltaService();
  final greeting = GreetingService(clock: () => testNow);
  final historyRange = HistoryRangeService(clock: () => testNow);
  const historyEntries = HistoryEntryService();
  const historyChart = HistoryChartService();
  final insights = insightsService ?? const NoopInsightsService();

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
  getIt.registerFactoryParam<LiveMonitorController, AuthUser, PatientProfile>(
    (user, profile) => LiveMonitorController(
      user: user,
      profile: profile,
      readingRepository: readingsRepository,
      connectionRepository: connectionsRepository,
      processingService: processing,
      evaluatorService: evaluator,
      deltaService: deltas,
      greetingService: greeting,
      isSimulatedReadings: isSimulatedReadings,
      clock: () => testNow,
    ),
  );
  getIt.registerLazySingleton<HistoryRangeService>(() => historyRange);
  getIt.registerLazySingleton<HistoryEntryService>(() => historyEntries);
  getIt.registerLazySingleton<HistoryChartService>(() => historyChart);
  getIt.registerLazySingleton<InsightsService>(() => insights);
  getIt.registerFactoryParam<HistoryController, AuthUser, PatientProfile>(
    (user, profile) => HistoryController(
      user: user,
      profile: profile,
      readingRepository: readingsRepository,
      connectionRepository: connectionsRepository,
      entryService: historyEntries,
      chartService: historyChart,
      rangeService: historyRange,
      insightsService: insights,
    ),
  );

  addTearDown(() async {
    await session.close();
    await authRepository.close();
    await readingsRepository.close();
    await connectionsRepository.close();
    await getIt.reset();
  });

  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  // Collapse the live dot pulse and state animations so pumpAndSettle ends.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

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
    readingRepository: readingsRepository,
    connectionRepository: connectionsRepository,
    session: session,
    router: router,
  );
}
