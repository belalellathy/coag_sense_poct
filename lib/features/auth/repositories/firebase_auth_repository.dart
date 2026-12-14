import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../models/auth_user.dart';
import 'auth_repository.dart';

/// Firebase implementation of [AuthRepository].
///
/// All Firebase error codes are mapped to [AuthFailureReason] here; no raw
/// code or message leaves this class.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  @override
  Stream<AuthUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_toAuthUser);
  }

  @override
  Future<Either<AuthFailure, AuthUser>> signIn(
    String email,
    String password,
  ) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return const Left(AuthFailure(AuthFailureReason.unknown));
      }
      return Right(_toAuthUser(user)!);
    } on FirebaseAuthException catch (error) {
      return Left(_mapErrorCode(error.code));
    } on Exception {
      return const Left(AuthFailure(AuthFailureReason.unknown));
    }
  }

  @override
  Future<Either<AuthFailure, AuthUser>> signUp(
    String email,
    String password,
  ) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return const Left(AuthFailure(AuthFailureReason.unknown));
      }
      return Right(_toAuthUser(user)!);
    } on FirebaseAuthException catch (error) {
      return Left(_mapErrorCode(error.code));
    } on Exception {
      return const Left(AuthFailure(AuthFailureReason.unknown));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      return Left(_mapErrorCode(error.code));
    } on Exception {
      return const Left(AuthFailure(AuthFailureReason.unknown));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> signOut() async {
    try {
      await _firebaseAuth.signOut();
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      return Left(_mapErrorCode(error.code));
    } on Exception {
      return const Left(AuthFailure(AuthFailureReason.unknown));
    }
  }

  AuthUser? _toAuthUser(User? user) {
    if (user == null) {
      return null;
    }
    return AuthUser(uid: user.uid, email: user.email ?? '');
  }

  AuthFailure _mapErrorCode(String code) {
    final reason = switch (code) {
      'invalid-email' => AuthFailureReason.invalidEmail,
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' ||
      'invalid-login-credentials' => AuthFailureReason.invalidCredentials,
      'email-already-in-use' => AuthFailureReason.emailAlreadyInUse,
      'weak-password' => AuthFailureReason.weakPassword,
      'network-request-failed' => AuthFailureReason.networkError,
      'too-many-requests' => AuthFailureReason.tooManyRequests,
      'user-disabled' => AuthFailureReason.userDisabled,
      'operation-not-allowed' => AuthFailureReason.operationNotAllowed,
      _ => AuthFailureReason.unknown,
    };
    return AuthFailure(reason);
  }
}
