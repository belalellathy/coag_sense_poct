import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../models/auth_user.dart';

/// Contract for authentication. Firebase types and error codes stay inside the
/// Firebase implementation.
abstract interface class AuthRepository {
  /// Emits the current user immediately, then every auth-state change.
  Stream<AuthUser?> authStateChanges();

  Future<Either<AuthFailure, AuthUser>> signIn(String email, String password);

  /// Creates the Auth account only; the profile is saved separately.
  Future<Either<AuthFailure, AuthUser>> signUp(String email, String password);

  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail(String email);

  Future<Either<AuthFailure, Unit>> signOut();
}
