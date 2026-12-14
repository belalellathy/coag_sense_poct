import 'dart:async';

import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/controllers/auth_session_controller.dart';
import 'package:coag_sense_poct/features/auth/controllers/auth_session_state.dart';
import 'package:coag_sense_poct/features/auth/controllers/create_account_controller.dart';
import 'package:coag_sense_poct/features/auth/controllers/create_account_state.dart';
import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:coag_sense_poct/features/auth/models/sign_up_data.dart';
import 'package:coag_sense_poct/features/auth/services/auth_formatter.dart';
import 'package:coag_sense_poct/features/auth/services/profile_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../fakes/fake_profile_repository.dart';
import '../../../fakes/test_profile.dart';

const SignUpData validData = SignUpData(
  fullName: '  Elena Rostova ',
  email: ' Elena.Rostova@Clinic.ORG ',
  password: 'secret',
  age: '54',
  gender: 'Female',
  lastLabPt: '12,9',
  lastLabInr: '1,1',
  takingAnticoagulants: false,
);

void main() {
  late FakeAuthRepository authRepository;
  late FakeProfileRepository profileRepository;
  late AuthSessionController session;
  const formatter = AuthFormatter();
  const validation = ProfileValidationService();

  CreateAccountController build() => CreateAccountController(
    session: session,
    authRepository: authRepository,
    profileRepository: profileRepository,
    formatter: formatter,
    validation: validation,
  );

  setUp(() {
    profileRepository = FakeProfileRepository(profile: testProfile);
  });

  tearDown(() async {
    await session.close();
    await authRepository.close();
  });

  Future<void> createSession({AuthUser? user}) async {
    authRepository = FakeAuthRepository(initialUser: user);
    session = AuthSessionController(authRepository, profileRepository);
    await pumpEventQueue();
  }

  test('sign-up success saves the profile with normalized values', () async {
    await createSession();
    authRepository.onSignUp = (_, _) async => const Right(testUser);
    final controller = build();
    addTearDown(controller.close);

    await controller.createAccount(validData);

    expect(authRepository.signUpCalls, 1);
    expect(authRepository.lastSignUpEmail, 'elena.rostova@clinic.org');
    expect(profileRepository.saveCalls, 1);
    final saved = profileRepository.lastSavedProfile!;
    expect(saved.fullName, 'Elena Rostova');
    expect(saved.email, 'elena.rostova@clinic.org');
    expect(saved.age, 54);
    expect(saved.lastLabPt, 12.9);
    expect(saved.lastLabInr, 1.1);
    expect(controller.state.canRetrySaveProfile, isFalse);
    expect(controller.state.fieldErrors, isEmpty);
    expect(session.state, isA<AuthSessionAuthenticated>());
  });

  test('email in use shows a banner and does not save a profile', () async {
    await createSession();
    authRepository.onSignUp = (_, _) async =>
        const Left(AuthFailure(AuthFailureReason.emailAlreadyInUse));
    final controller = build();
    addTearDown(controller.close);

    await controller.createAccount(validData);

    expect(controller.state.generalError, AppStrings.emailAlreadyInUse);
    expect(controller.state.canRetrySaveProfile, isFalse);
    expect(profileRepository.saveCalls, 0);
    expect(session.state, isA<AuthSessionUnauthenticated>());
  });

  test('profile save failure retains values and Retry succeeds without a '
      'second createUser call', () async {
    await createSession();
    authRepository.onSignUp = (_, _) async => const Right(testUser);
    profileRepository.saveResult = const Left(
      ProfileFailure(ProfileFailureReason.networkError),
    );
    final controller = build();
    addTearDown(controller.close);

    await controller.createAccount(validData);

    expect(controller.state.canRetrySaveProfile, isTrue);
    expect(controller.state.generalError, AppStrings.profileSaveFailed);
    expect(controller.state.pendingProfile, isNotNull);
    expect(session.state, isNot(isA<AuthSessionAuthenticated>()));
    expect(authRepository.signUpCalls, 1);

    profileRepository.saveResult = const Right(unit);
    await controller.retrySaveProfile();

    expect(profileRepository.saveCalls, 2);
    expect(authRepository.signUpCalls, 1);
    expect(controller.state.canRetrySaveProfile, isFalse);
    expect(session.state, isA<AuthSessionAuthenticated>());
  });

  test('validation errors block all network calls', () async {
    await createSession();
    final controller = build();
    addTearDown(controller.close);

    await controller.createAccount(
      const SignUpData(
        fullName: ' ',
        email: 'bad',
        password: '12345',
        age: '17',
        gender: '',
        lastLabPt: '4.9',
        lastLabInr: '10.1',
        takingAnticoagulants: false,
      ),
    );

    expect(controller.state.fieldErrors.keys, {
      CreateAccountField.fullName,
      CreateAccountField.email,
      CreateAccountField.password,
      CreateAccountField.age,
      CreateAccountField.gender,
      CreateAccountField.lastLabPt,
      CreateAccountField.lastLabInr,
    });
    expect(authRepository.signUpCalls, 0);
    expect(profileRepository.saveCalls, 0);
  });

  test('a decimal age is rejected', () async {
    await createSession();
    final controller = build();
    addTearDown(controller.close);

    await controller.createAccount(
      const SignUpData(
        fullName: 'Elena',
        email: 'elena@clinic.org',
        password: 'secret',
        age: '54.5',
        gender: 'Female',
        lastLabPt: '12.9',
        lastLabInr: '1.1',
        takingAnticoagulants: false,
      ),
    );

    expect(controller.state.fieldErrors[CreateAccountField.age], isNotNull);
    expect(authRepository.signUpCalls, 0);
  });

  test('double submit is ignored while sign-up is in flight', () async {
    await createSession();
    final completer = Completer<Either<AuthFailure, AuthUser>>();
    authRepository.onSignUp = (_, _) => completer.future;
    final controller = build();
    addTearDown(controller.close);

    final first = controller.createAccount(validData);
    final second = controller.createAccount(validData);

    expect(authRepository.signUpCalls, 1);
    completer.complete(const Right(testUser));
    await Future.wait([first, second]);

    expect(authRepository.signUpCalls, 1);
  });

  test('the session never becomes authenticated before the profile write '
      'completes', () async {
    profileRepository.getResult = const Left(
      ProfileFailure(ProfileFailureReason.notFound),
    );
    await createSession();
    authRepository.onSignUp = (_, _) async {
      authRepository.emit(testUser);
      return const Right(testUser);
    };
    final saveCompleter = Completer<Either<ProfileFailure, Unit>>();
    profileRepository.onSave = (_, _) => saveCompleter.future;
    final controller = build();
    addTearDown(controller.close);

    final future = controller.createAccount(validData);
    await pumpEventQueue();

    expect(session.isSignUpFlowActive, isTrue);
    expect(session.state, isNot(isA<AuthSessionAuthenticated>()));

    saveCompleter.complete(const Right(unit));
    await future;

    expect(session.state, isA<AuthSessionAuthenticated>());
  });

  test(
    'recovery mode saves only the profile and keeps the auth user',
    () async {
      profileRepository = FakeProfileRepository(
        getResult: const Left(ProfileFailure(ProfileFailureReason.notFound)),
      );
      await createSession(user: testUser);
      expect(session.state, isA<AuthSessionProfileRequired>());

      final controller = build();
      addTearDown(controller.close);
      expect(controller.isRecoveryMode, isTrue);
      expect(controller.recoveryEmail, testUser.email);

      await controller.saveRecoveryProfile(
        fullName: 'Elena Rostova',
        age: '54',
        gender: 'Female',
        lastLabPt: '12.9',
        lastLabInr: '1.1',
        takingAnticoagulants: false,
      );

      expect(authRepository.signUpCalls, 0);
      expect(profileRepository.saveCalls, 1);
      expect(profileRepository.lastSavedUid, testUser.uid);
      expect(
        profileRepository.lastSavedProfile?.email,
        'elena.rostova@clinic.org',
      );
      expect(session.state, isA<AuthSessionAuthenticated>());
    },
  );

  test('recovery validation errors block the profile write', () async {
    profileRepository = FakeProfileRepository(
      getResult: const Left(ProfileFailure(ProfileFailureReason.notFound)),
    );
    await createSession(user: testUser);
    final controller = build();
    addTearDown(controller.close);

    await controller.saveRecoveryProfile(
      fullName: '',
      age: '17',
      gender: null,
      lastLabPt: '4.9',
      lastLabInr: '10.1',
      takingAnticoagulants: false,
    );

    expect(controller.state.fieldErrors, isNotEmpty);
    expect(profileRepository.saveCalls, 0);
  });
}
