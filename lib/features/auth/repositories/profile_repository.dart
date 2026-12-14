import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../models/patient_profile.dart';

/// Contract for the one-time profile read and single profile write.
abstract interface class ProfileRepository {
  /// One-time `get()` of `users/{uid}/profile`.
  Future<Either<ProfileFailure, PatientProfile>> getProfile(String uid);

  /// Single `set()` of `users/{uid}/profile`.
  Future<Either<ProfileFailure, Unit>> saveProfile(
    String uid,
    PatientProfile profile,
  );
}
