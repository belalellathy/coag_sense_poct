import 'package:equatable/equatable.dart';

/// Base type for expected, recoverable errors.
///
/// Use cases return `Either<Failure, T>` so callers must handle failures
/// explicitly instead of catching exceptions.
abstract class Failure extends Equatable {
  const Failure(this.message);

  /// Human-readable, user-presentable description of what went wrong.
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
