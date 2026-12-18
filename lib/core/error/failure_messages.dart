import '../constants/app_strings.dart';
import 'failures.dart';

/// Maps typed failures to centralized, user-facing copy.
///
/// Raw provider codes and messages never reach the UI.
String authFailureMessage(AuthFailureReason reason) {
  return switch (reason) {
    AuthFailureReason.invalidEmail => AppStrings.invalidEmail,
    AuthFailureReason.invalidCredentials => AppStrings.invalidCredentials,
    AuthFailureReason.emailAlreadyInUse => AppStrings.emailAlreadyInUse,
    AuthFailureReason.weakPassword => AppStrings.weakPassword,
    AuthFailureReason.networkError => AppStrings.networkError,
    AuthFailureReason.tooManyRequests => AppStrings.tooManyRequests,
    AuthFailureReason.userDisabled => AppStrings.userDisabled,
    AuthFailureReason.operationNotAllowed => AppStrings.unknownError,
    AuthFailureReason.unknown => AppStrings.unknownError,
  };
}

String profileFailureMessage(ProfileFailureReason reason) {
  return switch (reason) {
    ProfileFailureReason.networkError => AppStrings.networkError,
    ProfileFailureReason.permissionDenied => AppStrings.unknownError,
    ProfileFailureReason.notFound => AppStrings.unknownError,
    ProfileFailureReason.malformed => AppStrings.unknownError,
    ProfileFailureReason.unknown => AppStrings.unknownError,
  };
}

String readingsFailureMessage(ReadingsFailureReason reason) {
  return switch (reason) {
    ReadingsFailureReason.permissionDenied ||
    ReadingsFailureReason.networkError ||
    ReadingsFailureReason.malformed ||
    ReadingsFailureReason.unknown => AppStrings.readingsLoadFailed,
  };
}

/// Maps any expected [Failure] to a calm, user-facing message.
String failureMessage(Failure failure) {
  if (failure is AuthFailure) {
    return authFailureMessage(failure.reason);
  }
  if (failure is ProfileFailure) {
    return profileFailureMessage(failure.reason);
  }
  if (failure is ReadingsFailure) {
    return readingsFailureMessage(failure.reason);
  }
  return AppStrings.unknownError;
}
