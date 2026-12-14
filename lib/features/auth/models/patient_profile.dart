import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/constants/coagulation_constants.dart';
import '../../../core/constants/firebase_paths.dart';
import '../../../core/constants/profile_constants.dart';
import '../../../core/error/failures.dart';

/// The seven patient profile fields stored at `users/{uid}/profile`.
///
/// Immutable and [Equatable]. Reading uses [fromMap], which never throws: it
/// turns missing keys, wrong types, out-of-range values and unknown genders
/// into a typed [ProfileFailure] instead.
class PatientProfile extends Equatable {
  const PatientProfile({
    required this.fullName,
    required this.email,
    required this.age,
    required this.gender,
    required this.lastLabPt,
    required this.lastLabInr,
    required this.takingAnticoagulants,
  });

  final String fullName;
  final String email;
  final int age;
  final String gender;

  /// Baseline prothrombin time, in seconds.
  final double lastLabPt;

  /// Baseline INR.
  final double lastLabInr;

  final bool takingAnticoagulants;

  /// The exact map written with a single `set()`.
  Map<String, Object> toMap() {
    return <String, Object>{
      FirebasePaths.fullNameKey: fullName,
      FirebasePaths.emailKey: email,
      FirebasePaths.ageKey: age,
      FirebasePaths.genderKey: gender,
      FirebasePaths.lastLabPtKey: lastLabPt,
      FirebasePaths.lastLabInrKey: lastLabInr,
      FirebasePaths.takingAnticoagulantsKey: takingAnticoagulants,
    };
  }

  /// Safely parses a Realtime Database value.
  ///
  /// Realtime Database maps arrive as `Map<Object?, Object?>`, and numbers may
  /// arrive as `int` or `double`; both are handled.
  static Either<ProfileFailure, PatientProfile> fromMap(Object? raw) {
    if (raw == null) {
      return const Left(ProfileFailure(ProfileFailureReason.notFound));
    }
    if (raw is! Map) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    const requiredKeys = <String>[
      FirebasePaths.fullNameKey,
      FirebasePaths.emailKey,
      FirebasePaths.ageKey,
      FirebasePaths.genderKey,
      FirebasePaths.lastLabPtKey,
      FirebasePaths.lastLabInrKey,
      FirebasePaths.takingAnticoagulantsKey,
    ];
    for (final key in requiredKeys) {
      if (!raw.containsKey(key)) {
        return const Left(ProfileFailure(ProfileFailureReason.malformed));
      }
    }

    final fullName = raw[FirebasePaths.fullNameKey];
    if (fullName is! String ||
        fullName.trim().isEmpty ||
        fullName.trim().length > ProfileConstants.maximumFullNameLength) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    final email = raw[FirebasePaths.emailKey];
    if (email is! String || email.trim().isEmpty) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    final age = _asInteger(raw[FirebasePaths.ageKey]);
    if (age == null ||
        age < ProfileConstants.minimumAge ||
        age > ProfileConstants.maximumAge) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    final gender = raw[FirebasePaths.genderKey];
    if (gender is! String ||
        !ProfileConstants.allowedGenders.contains(gender)) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    final lastLabPt = _asFiniteDouble(raw[FirebasePaths.lastLabPtKey]);
    if (lastLabPt == null ||
        lastLabPt < CoagulationConstants.minimumPlausiblePtSeconds ||
        lastLabPt > CoagulationConstants.maximumPlausiblePtSeconds) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    final lastLabInr = _asFiniteDouble(raw[FirebasePaths.lastLabInrKey]);
    if (lastLabInr == null ||
        lastLabInr < CoagulationConstants.minimumBaselineInr ||
        lastLabInr > CoagulationConstants.maximumBaselineInr) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    final takingAnticoagulants = raw[FirebasePaths.takingAnticoagulantsKey];
    if (takingAnticoagulants is! bool) {
      return const Left(ProfileFailure(ProfileFailureReason.malformed));
    }

    return Right(
      PatientProfile(
        fullName: fullName.trim(),
        email: email.trim(),
        age: age,
        gender: gender,
        lastLabPt: lastLabPt,
        lastLabInr: lastLabInr,
        takingAnticoagulants: takingAnticoagulants,
      ),
    );
  }

  static int? _asInteger(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is double && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    return null;
  }

  static double? _asFiniteDouble(Object? value) {
    if (value is num) {
      final result = value.toDouble();
      return result.isFinite ? result : null;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    fullName,
    email,
    age,
    gender,
    lastLabPt,
    lastLabInr,
    takingAnticoagulants,
  ];
}
