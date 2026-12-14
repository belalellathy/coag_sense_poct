import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/controllers/sign_in_controller.dart';
import 'package:coag_sense_poct/features/auth/controllers/sign_in_state.dart';
import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:coag_sense_poct/features/auth/services/auth_formatter.dart';
import 'package:coag_sense_poct/features/auth/services/profile_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../fakes/test_profile.dart';

void main() {
  late FakeAuthRepository authRepository;
  const formatter = AuthFormatter();
  const validation = ProfileValidationService();

  setUp(() {
    authRepository = FakeAuthRepository();
  });

  tearDown(() async {
    await authRepository.close();
  });

  SignInController build() =>
      SignInController(authRepository, formatter, validation);

  blocTest<SignInController, SignInState>(
    'sign in success normalizes the email and clears errors',
    build: build,
    act: (controller) =>
        controller.signIn('  Elena.Rostova@Clinic.ORG ', 'secret'),
    expect: () => [
      isA<SignInState>().having(
        (state) => state.submitting,
        'submitting',
        true,
      ),
      isA<SignInState>()
          .having((state) => state.submitting, 'submitting', false)
          .having((state) => state.errorMessage, 'error', isNull),
    ],
    verify: (_) {
      expect(authRepository.lastSignInEmail, 'elena.rostova@clinic.org');
    },
  );

  final failureCases = <AuthFailureReason, String>{
    AuthFailureReason.invalidCredentials: AppStrings.invalidCredentials,
    AuthFailureReason.invalidEmail: AppStrings.invalidEmail,
    AuthFailureReason.networkError: AppStrings.networkError,
    AuthFailureReason.tooManyRequests: AppStrings.tooManyRequests,
    AuthFailureReason.userDisabled: AppStrings.userDisabled,
    AuthFailureReason.unknown: AppStrings.unknownError,
    AuthFailureReason.emailAlreadyInUse: AppStrings.emailAlreadyInUse,
    AuthFailureReason.weakPassword: AppStrings.weakPassword,
    AuthFailureReason.operationNotAllowed: AppStrings.unknownError,
  };

  for (final entry in failureCases.entries) {
    blocTest<SignInController, SignInState>(
      'maps ${entry.key.name} to its message',
      build: () {
        authRepository.onSignIn = (_, _) async =>
            Left<AuthFailure, AuthUser>(AuthFailure(entry.key));
        return build();
      },
      act: (controller) => controller.signIn('elena@clinic.org', 'secret'),
      expect: () => [
        isA<SignInState>().having(
          (state) => state.submitting,
          'submitting',
          true,
        ),
        isA<SignInState>()
            .having((state) => state.submitting, 'submitting', false)
            .having((state) => state.errorMessage, 'error', entry.value),
      ],
    );
  }

  blocTest<SignInController, SignInState>(
    'invalid email shows inline validation and skips the repository',
    build: build,
    act: (controller) => controller.signIn('not-an-email', 'secret'),
    expect: () => [
      isA<SignInState>().having(
        (state) => state.errorMessage,
        'error',
        AppStrings.invalidEmail,
      ),
    ],
    verify: (_) {
      expect(authRepository.signInCalls, 0);
    },
  );

  blocTest<SignInController, SignInState>(
    'empty password shows the password message',
    build: build,
    act: (controller) => controller.signIn('elena@clinic.org', ''),
    expect: () => [
      isA<SignInState>().having(
        (state) => state.errorMessage,
        'error',
        AppStrings.signInPasswordRequired,
      ),
    ],
  );

  test('double submit is ignored while a request is in flight', () async {
    final completer = Completer<Either<AuthFailure, AuthUser>>();
    authRepository.onSignIn = (_, _) => completer.future;
    final controller = build();
    addTearDown(controller.close);

    final first = controller.signIn('elena@clinic.org', 'secret');
    final second = controller.signIn('elena@clinic.org', 'secret');

    expect(controller.state.submitting, isTrue);
    expect(authRepository.signInCalls, 1);

    completer.complete(Right(testUser));
    await Future.wait([first, second]);
    expect(controller.state.submitting, isFalse);
    expect(authRepository.signInCalls, 1);
  });

  blocTest<SignInController, SignInState>(
    'forgot password success shows the neutral message',
    build: build,
    act: (controller) => controller.sendPasswordReset(' Elena@Clinic.org '),
    expect: () => [
      isA<SignInState>().having(
        (state) => state.resetSubmitting,
        'resetSubmitting',
        true,
      ),
      isA<SignInState>()
          .having((state) => state.resetSubmitting, 'resetSubmitting', false)
          .having(
            (state) => state.resetMessage,
            'resetMessage',
            AppStrings.resetLinkSentMessage,
          )
          .having((state) => state.resetError, 'resetError', isNull),
    ],
    verify: (_) {
      expect(authRepository.lastResetEmail, 'elena@clinic.org');
    },
  );

  blocTest<SignInController, SignInState>(
    'user not found still shows the neutral message',
    build: () {
      authRepository.onReset = (_) async =>
          const Left(AuthFailure(AuthFailureReason.invalidCredentials));
      return build();
    },
    act: (controller) => controller.sendPasswordReset('elena@clinic.org'),
    expect: () => [
      isA<SignInState>().having(
        (state) => state.resetSubmitting,
        'resetSubmitting',
        true,
      ),
      isA<SignInState>().having(
        (state) => state.resetMessage,
        'resetMessage',
        AppStrings.resetLinkSentMessage,
      ),
    ],
  );

  blocTest<SignInController, SignInState>(
    'forgot password network error shows the network message',
    build: () {
      authRepository.onReset = (_) async =>
          const Left(AuthFailure(AuthFailureReason.networkError));
      return build();
    },
    act: (controller) => controller.sendPasswordReset('elena@clinic.org'),
    expect: () => [
      isA<SignInState>().having(
        (state) => state.resetSubmitting,
        'resetSubmitting',
        true,
      ),
      isA<SignInState>().having(
        (state) => state.resetError,
        'resetError',
        AppStrings.networkError,
      ),
    ],
  );

  blocTest<SignInController, SignInState>(
    'forgot password invalid email shows inline validation',
    build: build,
    act: (controller) => controller.sendPasswordReset('bad'),
    expect: () => [
      isA<SignInState>().having(
        (state) => state.resetError,
        'resetError',
        AppStrings.invalidEmail,
      ),
    ],
    verify: (_) {
      expect(authRepository.resetCalls, 0);
    },
  );
}
