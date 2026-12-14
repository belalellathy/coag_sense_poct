import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/error/failure_messages.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/decimal_parser.dart';
import '../models/auth_user.dart';
import '../models/patient_profile.dart';
import '../models/sign_up_data.dart';
import '../repositories/auth_repository.dart';
import '../repositories/profile_repository.dart';
import '../services/auth_formatter.dart';
import '../services/profile_validation_service.dart';
import 'auth_session_controller.dart';
import 'auth_session_state.dart';
import 'create_account_state.dart';

/// Orchestrates sign-up as two steps: create the Auth account, then write the
/// profile.
///
/// If the profile write fails the user stays signed in, the profile values are
/// retained, and Retry re-attempts only the profile `set()`.
class CreateAccountController extends Cubit<CreateAccountState> {
  CreateAccountController({
    required this.session,
    required this.authRepository,
    required this.profileRepository,
    required this.formatter,
    required this.validation,
  }) : _recoveryUser = switch (session.state) {
         AuthSessionProfileRequired(:final user) => user,
         _ => null,
       },
       super(const CreateAccountState()) {
    if (_recoveryUser != null) {
      emit(state.copyWith(user: _recoveryUser));
    }
  }

  final AuthSessionController session;
  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final AuthFormatter formatter;
  final ProfileValidationService validation;
  final AuthUser? _recoveryUser;

  /// True when the signed-in user needs a profile (recovery mode).
  bool get isRecoveryMode => _recoveryUser != null;

  /// The read-only email shown in recovery mode.
  String? get recoveryEmail => _recoveryUser?.email;

  /// Creates the Auth account, then writes the profile.
  Future<void> createAccount(SignUpData data) async {
    if (state.submitting) {
      return;
    }

    final errors = <String, String>{};
    _addError(
      errors,
      CreateAccountField.fullName,
      validation.validateFullName(data.fullName),
    );
    _addError(
      errors,
      CreateAccountField.email,
      validation.validateEmail(data.email),
    );
    _addError(
      errors,
      CreateAccountField.password,
      validation.validateSignUpPassword(data.password),
    );
    _addError(errors, CreateAccountField.age, validation.validateAge(data.age));
    _addError(
      errors,
      CreateAccountField.gender,
      validation.validateGender(data.gender),
    );
    _addError(
      errors,
      CreateAccountField.lastLabPt,
      validation.validateBaselinePt(data.lastLabPt),
    );
    _addError(
      errors,
      CreateAccountField.lastLabInr,
      validation.validateBaselineInr(data.lastLabInr),
    );

    if (errors.isNotEmpty) {
      emit(
        state.copyWith(
          fieldErrors: errors,
          generalError: null,
          submitting: false,
        ),
      );
      return;
    }

    final email = formatter.normalizeEmail(data.email);
    emit(
      state.copyWith(
        submitting: true,
        fieldErrors: const {},
        generalError: null,
        canRetrySaveProfile: false,
      ),
    );

    final result = await authRepository.signUp(email, data.password);
    if (isClosed) {
      return;
    }

    if (result.isLeft()) {
      final failure = result.getLeft().toNullable();
      emit(
        state.copyWith(
          submitting: false,
          generalError: authFailureMessage(
            failure?.reason ?? AuthFailureReason.unknown,
          ),
        ),
      );
      return;
    }

    final user = result.getRight().toNullable();
    if (user == null) {
      emit(
        state.copyWith(
          submitting: false,
          generalError: AppStrings.unknownError,
        ),
      );
      return;
    }

    session.beginSignUpFlow(user.uid);
    final profile = PatientProfile(
      fullName: formatter.normalizeFullName(data.fullName),
      email: email,
      age: int.parse(data.age.trim()),
      gender: data.gender,
      lastLabPt: DecimalParser.parse(data.lastLabPt)!,
      lastLabInr: DecimalParser.parse(data.lastLabInr)!,
      takingAnticoagulants: data.takingAnticoagulants,
    );
    await _saveProfile(user, profile);
  }

  /// Recovery mode: writes only the profile for the signed-in user.
  Future<void> saveRecoveryProfile({
    required String fullName,
    required String age,
    required String? gender,
    required String lastLabPt,
    required String lastLabInr,
    required bool takingAnticoagulants,
  }) async {
    final user = _recoveryUser;
    if (state.submitting || user == null) {
      return;
    }

    final errors = <String, String>{};
    _addError(
      errors,
      CreateAccountField.fullName,
      validation.validateFullName(fullName),
    );
    _addError(errors, CreateAccountField.age, validation.validateAge(age));
    _addError(
      errors,
      CreateAccountField.gender,
      validation.validateGender(gender),
    );
    _addError(
      errors,
      CreateAccountField.lastLabPt,
      validation.validateBaselinePt(lastLabPt),
    );
    _addError(
      errors,
      CreateAccountField.lastLabInr,
      validation.validateBaselineInr(lastLabInr),
    );

    if (errors.isNotEmpty) {
      emit(
        state.copyWith(
          fieldErrors: errors,
          generalError: null,
          submitting: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        submitting: true,
        fieldErrors: const {},
        generalError: null,
        canRetrySaveProfile: false,
      ),
    );

    final profile = PatientProfile(
      fullName: formatter.normalizeFullName(fullName),
      email: formatter.normalizeEmail(user.email),
      age: int.parse(age.trim()),
      gender: gender!,
      lastLabPt: DecimalParser.parse(lastLabPt)!,
      lastLabInr: DecimalParser.parse(lastLabInr)!,
      takingAnticoagulants: takingAnticoagulants,
    );
    await _saveProfile(user, profile);
  }

  /// Re-attempts only the profile write; never calls `createUser` again.
  Future<void> retrySaveProfile() async {
    final profile = state.pendingProfile;
    final user = state.user;
    if (state.submitting || !state.canRetrySaveProfile) {
      return;
    }
    if (profile == null || user == null) {
      return;
    }

    emit(
      state.copyWith(
        submitting: true,
        canRetrySaveProfile: false,
        generalError: null,
      ),
    );
    await _saveProfile(user, profile);
  }

  Future<void> _saveProfile(AuthUser user, PatientProfile profile) async {
    final result = await profileRepository.saveProfile(user.uid, profile);
    if (isClosed) {
      return;
    }

    if (result.isRight()) {
      emit(
        state.copyWith(
          submitting: false,
          canRetrySaveProfile: false,
          pendingProfile: profile,
          user: user,
          generalError: null,
        ),
      );
      session.completeProfileSetup(user, profile);
      return;
    }

    emit(
      state.copyWith(
        submitting: false,
        canRetrySaveProfile: true,
        pendingProfile: profile,
        user: user,
        generalError: AppStrings.profileSaveFailed,
      ),
    );
  }

  void _addError(Map<String, String> errors, String field, String? message) {
    if (message != null) {
      errors[field] = message;
    }
  }
}
