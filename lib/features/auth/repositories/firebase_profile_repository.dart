import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/constants/firebase_paths.dart';
import '../../../core/error/failures.dart';
import '../models/patient_profile.dart';
import 'profile_repository.dart';

/// Firebase implementation of [ProfileRepository].
///
/// The profile is read with one `get()` and written with one `set()`. Firebase
/// error codes are mapped here and never exposed to callers.
class FirebaseProfileRepository implements ProfileRepository {
  const FirebaseProfileRepository(this._database);

  final FirebaseDatabase _database;

  @override
  Future<Either<ProfileFailure, PatientProfile>> getProfile(String uid) async {
    try {
      final snapshot = await _database
          .ref(FirebasePaths.userProfile(uid))
          .get();
      return PatientProfile.fromMap(snapshot.value);
    } on FirebaseException catch (error) {
      return Left(_mapErrorCode(error.code));
    } on Exception {
      return const Left(ProfileFailure(ProfileFailureReason.networkError));
    }
  }

  @override
  Future<Either<ProfileFailure, Unit>> saveProfile(
    String uid,
    PatientProfile profile,
  ) async {
    try {
      await _database.ref(FirebasePaths.userProfile(uid)).set(profile.toMap());
      return const Right(unit);
    } on FirebaseException catch (error) {
      return Left(_mapErrorCode(error.code));
    } on Exception {
      return const Left(ProfileFailure(ProfileFailureReason.networkError));
    }
  }

  ProfileFailure _mapErrorCode(String code) {
    final reason = switch (code) {
      'permission-denied' => ProfileFailureReason.permissionDenied,
      'network-request-failed' ||
      'unavailable' ||
      'disconnected' ||
      'max-retries' => ProfileFailureReason.networkError,
      _ => ProfileFailureReason.networkError,
    };
    return ProfileFailure(reason);
  }
}
