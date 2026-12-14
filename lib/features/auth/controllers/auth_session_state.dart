import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../models/auth_user.dart';
import '../models/patient_profile.dart';

/// State of the app-wide session.
sealed class AuthSessionState extends Equatable {
  const AuthSessionState();

  @override
  List<Object?> get props => const [];
}

/// The session is being resolved; show the splash view.
final class AuthSessionInitializing extends AuthSessionState {
  const AuthSessionInitializing();
}

/// No signed-in user; show Sign In.
final class AuthSessionUnauthenticated extends AuthSessionState {
  const AuthSessionUnauthenticated();
}

/// A signed-in user with a readable profile; show the main shell.
final class AuthSessionAuthenticated extends AuthSessionState {
  const AuthSessionAuthenticated({required this.user, required this.profile});

  final AuthUser user;
  final PatientProfile profile;

  @override
  List<Object?> get props => [user, profile];
}

/// A signed-in user whose profile is missing or malformed; show Create Account
/// in recovery mode.
final class AuthSessionProfileRequired extends AuthSessionState {
  const AuthSessionProfileRequired({required this.user});

  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

/// The session could not be resolved; show the session error view.
final class AuthSessionError extends AuthSessionState {
  const AuthSessionError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
