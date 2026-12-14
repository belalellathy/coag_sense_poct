import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../models/auth_user.dart';
import '../models/patient_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/profile_repository.dart';
import 'auth_session_state.dart';

/// Owns the app-wide session and drives routing.
///
/// It subscribes to auth-state changes, reads the profile once per signed-in
/// user, and never emits [AuthSessionAuthenticated] before a profile exists.
class AuthSessionController extends Cubit<AuthSessionState> {
  AuthSessionController(this._authRepository, this._profileRepository)
    : super(const AuthSessionInitializing()) {
    _subscription = _authRepository.authStateChanges().listen(
      _handleAuthUser,
      onError: (_) {
        if (!isClosed) {
          emit(
            const AuthSessionError(
              failure: AuthFailure(AuthFailureReason.unknown),
            ),
          );
        }
      },
    );
  }

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  StreamSubscription<AuthUser?>? _subscription;
  AuthUser? _currentUser;
  bool _signUpFlowActive = false;
  String? _signUpFlowUid;
  int _resolveToken = 0;

  /// Whether a sign-up flow is between account creation and profile save.
  bool get isSignUpFlowActive => _signUpFlowActive;

  Future<void> _handleAuthUser(AuthUser? user) async {
    if (isClosed) {
      return;
    }
    if (user == null) {
      _currentUser = null;
      _signUpFlowActive = false;
      _signUpFlowUid = null;
      _resolveToken++;
      emit(const AuthSessionUnauthenticated());
      return;
    }

    _currentUser = user;

    // Ignore auth events for the user whose sign-up flow is still writing the
    // profile, so the shell cannot open before the write finishes.
    if (_signUpFlowActive && user.uid == _signUpFlowUid) {
      return;
    }

    await _resolveProfile(user);
  }

  Future<void> _resolveProfile(AuthUser user) async {
    final token = ++_resolveToken;
    final result = await _profileRepository.getProfile(user.uid);
    if (isClosed || token != _resolveToken) {
      return;
    }

    if (result.isLeft()) {
      final failure = result.getLeft().toNullable();
      if (failure == null) {
        emit(
          const AuthSessionError(
            failure: ProfileFailure(ProfileFailureReason.unknown),
          ),
        );
        return;
      }
      switch (failure.reason) {
        case ProfileFailureReason.notFound:
        case ProfileFailureReason.malformed:
          emit(AuthSessionProfileRequired(user: user));
        case ProfileFailureReason.permissionDenied:
        case ProfileFailureReason.networkError:
        case ProfileFailureReason.unknown:
          emit(AuthSessionError(failure: failure));
      }
      return;
    }

    final profile = result.getRight().toNullable();
    if (profile == null) {
      emit(
        const AuthSessionError(
          failure: ProfileFailure(ProfileFailureReason.unknown),
        ),
      );
      return;
    }
    emit(AuthSessionAuthenticated(user: user, profile: profile));
  }

  /// Marks the start of the sign-up flow so auth events are ignored until the
  /// profile write completes.
  void beginSignUpFlow(String uid) {
    _signUpFlowActive = true;
    _signUpFlowUid = uid;
    _resolveToken++;
  }

  /// Announces that the profile was saved; the session can now open the shell.
  void completeProfileSetup(AuthUser user, PatientProfile profile) {
    _signUpFlowActive = false;
    _signUpFlowUid = null;
    _currentUser = user;
    _resolveToken++;
    if (!isClosed) {
      emit(AuthSessionAuthenticated(user: user, profile: profile));
    }
  }

  /// Re-reads the profile for the current user, or clears the session.
  Future<void> retryResolveSession() async {
    final user = _currentUser;
    if (user == null) {
      if (!isClosed) {
        emit(const AuthSessionUnauthenticated());
      }
      return;
    }
    if (!isClosed) {
      emit(const AuthSessionInitializing());
    }
    await _resolveProfile(user);
  }

  Future<void> signOut() async {
    _signUpFlowActive = false;
    _signUpFlowUid = null;
    _resolveToken++;
    final result = await _authRepository.signOut();
    if (isClosed) {
      return;
    }
    if (result.isLeft()) {
      final failure = result.getLeft().toNullable();
      emit(
        AuthSessionError(
          failure: failure ?? const AuthFailure(AuthFailureReason.unknown),
        ),
      );
      return;
    }
    _currentUser = null;
    emit(const AuthSessionUnauthenticated());
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
