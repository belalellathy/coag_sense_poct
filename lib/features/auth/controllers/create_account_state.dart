import 'package:equatable/equatable.dart';

import '../models/auth_user.dart';
import '../models/patient_profile.dart';

/// Keys for per-field validation errors.
abstract final class CreateAccountField {
  static const String fullName = 'fullName';
  static const String email = 'email';
  static const String password = 'password';
  static const String age = 'age';
  static const String gender = 'gender';
  static const String lastLabPt = 'lastLabPt';
  static const String lastLabInr = 'lastLabInr';
}

const Object _unset = Object();

/// Form state for Create Account, including the profile-save retry state.
///
/// It never holds the password. After step 1 succeeds, [user] and
/// [pendingProfile] let Retry re-attempt only the profile write.
class CreateAccountState extends Equatable {
  const CreateAccountState({
    this.submitting = false,
    this.fieldErrors = const {},
    this.generalError,
    this.canRetrySaveProfile = false,
    this.pendingProfile,
    this.user,
  });

  final bool submitting;
  final Map<String, String> fieldErrors;
  final String? generalError;
  final bool canRetrySaveProfile;
  final PatientProfile? pendingProfile;
  final AuthUser? user;

  CreateAccountState copyWith({
    bool? submitting,
    Map<String, String>? fieldErrors,
    Object? generalError = _unset,
    bool? canRetrySaveProfile,
    Object? pendingProfile = _unset,
    Object? user = _unset,
  }) {
    return CreateAccountState(
      submitting: submitting ?? this.submitting,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      generalError: identical(generalError, _unset)
          ? this.generalError
          : generalError as String?,
      canRetrySaveProfile: canRetrySaveProfile ?? this.canRetrySaveProfile,
      pendingProfile: identical(pendingProfile, _unset)
          ? this.pendingProfile
          : pendingProfile as PatientProfile?,
      user: identical(user, _unset) ? this.user : user as AuthUser?,
    );
  }

  @override
  List<Object?> get props => [
    submitting,
    fieldErrors,
    generalError,
    canRetrySaveProfile,
    pendingProfile,
    user,
  ];
}
