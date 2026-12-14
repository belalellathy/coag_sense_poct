import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/controllers/auth_session_controller.dart';
import 'package:coag_sense_poct/features/auth/controllers/auth_session_state.dart';
import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:coag_sense_poct/features/auth/models/patient_profile.dart';
import 'package:coag_sense_poct/features/auth/repositories/auth_repository.dart';
import 'package:coag_sense_poct/features/auth/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../fakes/fake_profile_repository.dart';
import '../../../fakes/test_profile.dart';

void main() {
  late FakeAuthRepository authRepository;
  late FakeProfileRepository profileRepository;

  setUp(() {
    authRepository = FakeAuthRepository(initialUser: testUser);
    profileRepository = FakeProfileRepository(profile: testProfile);
  });

  tearDown(() async {
    await authRepository.close();
  });

  blocTest<AuthSessionController, AuthSessionState>(
    'resolves a found profile to authenticated',
    build: () => AuthSessionController(authRepository, profileRepository),
    wait: const Duration(milliseconds: 10),
    expect: () => [
      isA<AuthSessionAuthenticated>()
          .having((state) => state.user, 'user', testUser)
          .having((state) => state.profile, 'profile', testProfile),
    ],
  );

  blocTest<AuthSessionController, AuthSessionState>(
    'a missing profile becomes profileRequired',
    build: () {
      profileRepository.getResult = const Left(
        ProfileFailure(ProfileFailureReason.notFound),
      );
      return AuthSessionController(authRepository, profileRepository);
    },
    wait: const Duration(milliseconds: 10),
    expect: () => [
      isA<AuthSessionProfileRequired>().having(
        (state) => state.user,
        'user',
        testUser,
      ),
    ],
  );

  blocTest<AuthSessionController, AuthSessionState>(
    'a malformed profile becomes profileRequired',
    build: () {
      profileRepository.getResult = const Left(
        ProfileFailure(ProfileFailureReason.malformed),
      );
      return AuthSessionController(authRepository, profileRepository);
    },
    wait: const Duration(milliseconds: 10),
    expect: () => [isA<AuthSessionProfileRequired>()],
  );

  blocTest<AuthSessionController, AuthSessionState>(
    'a network failure becomes sessionError',
    build: () {
      profileRepository.getResult = const Left(
        ProfileFailure(ProfileFailureReason.networkError),
      );
      return AuthSessionController(authRepository, profileRepository);
    },
    wait: const Duration(milliseconds: 10),
    expect: () => [isA<AuthSessionError>()],
  );

  blocTest<AuthSessionController, AuthSessionState>(
    'sign out resolves to unauthenticated',
    build: () => AuthSessionController(authRepository, profileRepository),
    wait: const Duration(milliseconds: 10),
    act: (controller) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await controller.signOut();
    },
    expect: () => [
      isA<AuthSessionAuthenticated>(),
      isA<AuthSessionUnauthenticated>(),
    ],
  );

  blocTest<AuthSessionController, AuthSessionState>(
    'never emits authenticated while the profile read is pending',
    build: () {
      final completer = Completer<Either<ProfileFailure, PatientProfile>>();
      profileRepository.onGet = (_) => completer.future;
      final controller = AuthSessionController(
        authRepository,
        profileRepository,
      );
      addTearDown(() {
        if (!completer.isCompleted) {
          completer.complete(
            const Left(ProfileFailure(ProfileFailureReason.unknown)),
          );
        }
      });
      return controller;
    },
    wait: const Duration(milliseconds: 10),
    expect: () => <AuthSessionState>[],
  );

  test(
    'becomes authenticated only after the profile write completes',
    () async {
      final auth = FakeAuthRepository(initialUser: null);
      final profiles = FakeProfileRepository(profile: testProfile);
      final session = AuthSessionController(auth, profiles);
      addTearDown(() async {
        await session.close();
        await auth.close();
      });

      auth.emit(testUser);
      await pumpEventQueue();

      expect(session.state, isA<AuthSessionAuthenticated>());
    },
  );

  test('ignores auth events for the user in an active sign-up flow', () async {
    final auth = FakeAuthRepository(initialUser: null);
    final profiles = FakeProfileRepository(profile: testProfile);
    final session = AuthSessionController(auth, profiles);
    addTearDown(() async {
      await session.close();
      await auth.close();
    });

    await pumpEventQueue();
    expect(session.state, isA<AuthSessionUnauthenticated>());

    session.beginSignUpFlow(testUser.uid);
    auth.emit(testUser);
    await pumpEventQueue();

    expect(session.state, isA<AuthSessionUnauthenticated>());
    expect(session.isSignUpFlowActive, isTrue);

    session.completeProfileSetup(testUser, testProfile);
    expect(session.state, isA<AuthSessionAuthenticated>());
    expect(session.isSignUpFlowActive, isFalse);
  });

  test('retryResolveSession re-reads the profile', () async {
    final auth = FakeAuthRepository(initialUser: testUser);
    final profiles = FakeProfileRepository(
      getResult: const Left(ProfileFailure(ProfileFailureReason.networkError)),
    );
    final session = AuthSessionController(auth, profiles);
    addTearDown(() async {
      await session.close();
      await auth.close();
    });

    await pumpEventQueue();
    expect(session.state, isA<AuthSessionError>());

    profiles.getResult = Right(testProfile);
    await session.retryResolveSession();

    expect(session.state, isA<AuthSessionAuthenticated>());
  });

  test('switching users re-resolves the profile', () async {
    final auth = FakeAuthRepository(initialUser: testUser);
    final profiles = FakeProfileRepository(profile: testProfile);
    final session = AuthSessionController(auth, profiles);
    addTearDown(() async {
      await session.close();
      await auth.close();
    });
    await pumpEventQueue();

    profiles.profile = null;
    auth.emit(const AuthUser(uid: 'uid-2', email: 'other@clinic.org'));
    await pumpEventQueue();

    expect(session.state, isA<AuthSessionProfileRequired>());
  });

  // Avoids an unused-import warning for AuthRepository while documenting the
  // contract used by the fakes.
  test('fake repositories implement the contracts', () {
    expect(authRepository, isA<AuthRepository>());
    expect(profileRepository, isA<ProfileRepository>());
  });
}
