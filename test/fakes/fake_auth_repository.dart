import 'dart:async';

import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:coag_sense_poct/features/auth/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// In-memory auth repository for tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initialUser}) : currentUser = initialUser;

  final StreamController<AuthUser?> _authController =
      StreamController<AuthUser?>.broadcast();

  AuthUser? currentUser;

  Future<Either<AuthFailure, AuthUser>> Function(String email, String password)?
  onSignIn;
  Future<Either<AuthFailure, AuthUser>> Function(String email, String password)?
  onSignUp;
  Future<Either<AuthFailure, Unit>> Function(String email)? onReset;

  int signInCalls = 0;
  int signUpCalls = 0;
  int resetCalls = 0;
  int signOutCalls = 0;
  String? lastSignInEmail;
  String? lastSignUpEmail;
  String? lastResetEmail;

  void emit(AuthUser? user) {
    currentUser = user;
    _authController.add(user);
  }

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield currentUser;
    yield* _authController.stream;
  }

  @override
  Future<Either<AuthFailure, AuthUser>> signIn(
    String email,
    String password,
  ) async {
    signInCalls++;
    lastSignInEmail = email;
    final handler = onSignIn;
    if (handler != null) {
      return handler(email, password);
    }
    final user = AuthUser(uid: 'uid-1', email: email);
    emit(user);
    return Right(user);
  }

  @override
  Future<Either<AuthFailure, AuthUser>> signUp(
    String email,
    String password,
  ) async {
    signUpCalls++;
    lastSignUpEmail = email;
    final handler = onSignUp;
    if (handler != null) {
      return handler(email, password);
    }
    final user = AuthUser(uid: 'uid-1', email: email);
    emit(user);
    return Right(user);
  }

  @override
  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail(String email) async {
    resetCalls++;
    lastResetEmail = email;
    final handler = onReset;
    if (handler != null) {
      return handler(email);
    }
    return const Right(unit);
  }

  @override
  Future<Either<AuthFailure, Unit>> signOut() async {
    signOutCalls++;
    emit(null);
    return const Right(unit);
  }

  Future<void> close() => _authController.close();
}
