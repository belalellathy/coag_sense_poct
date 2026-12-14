import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/models/patient_profile.dart';
import 'package:coag_sense_poct/features/auth/repositories/profile_repository.dart';
import 'package:fpdart/fpdart.dart';

/// In-memory profile repository for tests.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.profile, this.getResult, this.saveResult});

  PatientProfile? profile;

  Either<ProfileFailure, PatientProfile>? getResult;
  Either<ProfileFailure, Unit>? saveResult;

  Future<Either<ProfileFailure, PatientProfile>> Function(String uid)? onGet;
  Future<Either<ProfileFailure, Unit>> Function(
    String uid,
    PatientProfile profile,
  )?
  onSave;

  int getCalls = 0;
  int saveCalls = 0;
  String? lastSavedUid;
  PatientProfile? lastSavedProfile;

  @override
  Future<Either<ProfileFailure, PatientProfile>> getProfile(String uid) async {
    getCalls++;
    final handler = onGet;
    if (handler != null) {
      return handler(uid);
    }
    if (getResult != null) {
      return getResult!;
    }
    final current = profile;
    if (current != null) {
      return Right(current);
    }
    return const Left(ProfileFailure(ProfileFailureReason.notFound));
  }

  @override
  Future<Either<ProfileFailure, Unit>> saveProfile(
    String uid,
    PatientProfile profile,
  ) async {
    saveCalls++;
    lastSavedUid = uid;
    lastSavedProfile = profile;
    final handler = onSave;
    if (handler != null) {
      return handler(uid, profile);
    }
    return saveResult ?? const Right(unit);
  }
}
