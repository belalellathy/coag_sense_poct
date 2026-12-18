import 'package:equatable/equatable.dart';

/// Base type for expected, recoverable errors.
///
/// Use cases return `Either<Failure, T>` so callers must handle failures
/// explicitly instead of catching exceptions.
abstract class Failure extends Equatable {
  const Failure(this.message);

  /// Human-readable, user-presentable description of what went wrong.
  ///
  /// Auth and profile failures never put their [message] in the UI; views and
  /// controllers map their typed reason to a centralized string instead.
  final String message;

  @override
  List<Object?> get props => [message];
}

/// A PT reading that cannot produce a meaningful INR.
final class InvalidPtFailure extends Failure {
  const InvalidPtFailure({required this.ptSeconds, required String message})
    : super(message);

  /// The reading that failed validation, in seconds.
  final double ptSeconds;

  @override
  List<Object?> get props => [ptSeconds, message];
}

/// Typed reasons for authentication failures.
enum AuthFailureReason {
  invalidEmail,
  invalidCredentials,
  emailAlreadyInUse,
  weakPassword,
  networkError,
  tooManyRequests,
  userDisabled,
  operationNotAllowed,
  unknown,
}

/// An authentication failure that carries a reason, not a raw provider error.
final class AuthFailure extends Failure {
  const AuthFailure(this.reason) : super('Authentication request failed');

  final AuthFailureReason reason;

  @override
  List<Object?> get props => [reason, message];
}

/// Typed reasons for profile failures.
enum ProfileFailureReason {
  notFound,
  malformed,
  permissionDenied,
  networkError,
  unknown,
}

/// Typed reasons for PT reading failures.
enum ReadingsFailureReason {
  permissionDenied,
  networkError,
  malformed,
  unknown,
}

/// A PT readings read failure.
final class ReadingsFailure extends Failure {
  const ReadingsFailure(this.reason) : super('Readings request failed');

  final ReadingsFailureReason reason;

  @override
  List<Object?> get props => [reason, message];
}

/// A patient profile read or write failure.
final class ProfileFailure extends Failure {
  const ProfileFailure(this.reason) : super('Profile request failed');

  final ProfileFailureReason reason;

  @override
  List<Object?> get props => [reason, message];
}
