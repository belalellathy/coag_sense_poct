import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/error/failure_messages.dart';
import '../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_formatter.dart';
import '../services/profile_validation_service.dart';
import 'sign_in_state.dart';

/// Handles the Sign In form and the forgot-password request.
///
/// It never stores the password in state. On success it does nothing else;
/// [AuthSessionController] reacts to the auth stream.
class SignInController extends Cubit<SignInState> {
  SignInController(this._authRepository, this._formatter, this._validation)
    : super(const SignInState());

  final AuthRepository _authRepository;
  final AuthFormatter _formatter;
  final ProfileValidationService _validation;

  Future<void> signIn(String email, String password) async {
    if (state.submitting || state.resetSubmitting) {
      return;
    }

    final emailError = _validation.validateEmail(email);
    final passwordError = _validation.validateSignInPassword(password);
    final fieldError = emailError ?? passwordError;
    if (fieldError != null) {
      emit(state.copyWith(errorMessage: fieldError, submitting: false));
      return;
    }

    emit(state.copyWith(submitting: true, errorMessage: null));
    final result = await _authRepository.signIn(
      _formatter.normalizeEmail(email),
      password,
    );
    if (isClosed) {
      return;
    }

    if (result.isLeft()) {
      final failure = result.getLeft().toNullable();
      emit(
        state.copyWith(
          submitting: false,
          errorMessage: authFailureMessage(
            failure?.reason ?? AuthFailureReason.unknown,
          ),
        ),
      );
      return;
    }

    emit(state.copyWith(submitting: false, errorMessage: null));
  }

  Future<void> sendPasswordReset(String email) async {
    if (state.resetSubmitting || state.submitting) {
      return;
    }

    final emailError = _validation.validateEmail(email);
    if (emailError != null) {
      emit(
        state.copyWith(
          resetError: emailError,
          resetMessage: null,
          resetSubmitting: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        resetSubmitting: true,
        resetError: null,
        resetMessage: null,
      ),
    );
    final result = await _authRepository.sendPasswordResetEmail(
      _formatter.normalizeEmail(email),
    );
    if (isClosed) {
      return;
    }

    if (result.isRight()) {
      emit(
        state.copyWith(
          resetSubmitting: false,
          resetMessage: AppStrings.resetLinkSentMessage,
        ),
      );
      return;
    }

    final failure = result.getLeft().toNullable();
    final reason = failure?.reason ?? AuthFailureReason.unknown;
    if (reason == AuthFailureReason.invalidCredentials) {
      emit(
        state.copyWith(
          resetSubmitting: false,
          resetMessage: AppStrings.resetLinkSentMessage,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        resetSubmitting: false,
        resetError: authFailureMessage(reason),
      ),
    );
  }

  /// Clears reset feedback when the dialog closes.
  void clearResetFeedback() {
    emit(state.copyWith(resetMessage: null, resetError: null));
  }
}
