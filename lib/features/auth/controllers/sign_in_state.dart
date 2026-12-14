import 'package:equatable/equatable.dart';

const Object _unset = Object();

/// Form state for Sign In and its password-reset dialog.
class SignInState extends Equatable {
  const SignInState({
    this.submitting = false,
    this.errorMessage,
    this.resetSubmitting = false,
    this.resetMessage,
    this.resetError,
  });

  final bool submitting;
  final String? errorMessage;

  final bool resetSubmitting;
  final String? resetMessage;
  final String? resetError;

  SignInState copyWith({
    bool? submitting,
    Object? errorMessage = _unset,
    bool? resetSubmitting,
    Object? resetMessage = _unset,
    Object? resetError = _unset,
  }) {
    return SignInState(
      submitting: submitting ?? this.submitting,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      resetSubmitting: resetSubmitting ?? this.resetSubmitting,
      resetMessage: identical(resetMessage, _unset)
          ? this.resetMessage
          : resetMessage as String?,
      resetError: identical(resetError, _unset)
          ? this.resetError
          : resetError as String?,
    );
  }

  @override
  List<Object?> get props => [
    submitting,
    errorMessage,
    resetSubmitting,
    resetMessage,
    resetError,
  ];
}
