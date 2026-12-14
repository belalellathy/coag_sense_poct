import 'package:coag_sense_poct/core/constants/firebase_paths.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/models/patient_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const profile = PatientProfile(
    fullName: 'Elena Rostova',
    email: 'elena.rostova@clinic.org',
    age: 54,
    gender: 'Female',
    lastLabPt: 12.9,
    lastLabInr: 1.1,
    takingAnticoagulants: false,
  );

  Map<String, Object> validMap() => profile.toMap();

  test('toMap writes exactly the seven profile keys', () {
    final map = profile.toMap();

    expect(map.keys.toSet(), {
      FirebasePaths.fullNameKey,
      FirebasePaths.emailKey,
      FirebasePaths.ageKey,
      FirebasePaths.genderKey,
      FirebasePaths.lastLabPtKey,
      FirebasePaths.lastLabInrKey,
      FirebasePaths.takingAnticoagulantsKey,
    });
    expect(map[FirebasePaths.lastLabPtKey], 12.9);
    expect(map[FirebasePaths.takingAnticoagulantsKey], false);
  });

  test('round trip preserves every field', () {
    final result = PatientProfile.fromMap(
      Map<Object?, Object?>.from(profile.toMap()),
    );

    expect(result.isRight(), isTrue);
    expect(result.getRight().toNullable(), profile);
  });

  test('accepts int values for the number fields', () {
    final map = validMap()
      ..[FirebasePaths.lastLabPtKey] = 13
      ..[FirebasePaths.lastLabInrKey] = 1;

    final result = PatientProfile.fromMap(map);

    expect(result.isRight(), isTrue);
    final parsed = result.getRight().toNullable()!;
    expect(parsed.lastLabPt, 13.0);
    expect(parsed.lastLabInr, 1.0);
  });

  test('accepts an int-valued double for the age', () {
    final map = validMap()..[FirebasePaths.ageKey] = 54.0;

    final result = PatientProfile.fromMap(map);

    expect(result.isRight(), isTrue);
    expect(result.getRight().toNullable()!.age, 54);
  });

  test('a null node is notFound', () {
    final result = PatientProfile.fromMap(null);

    expect(
      result.getLeft().toNullable()?.reason,
      ProfileFailureReason.notFound,
    );
  });

  test('a missing key is malformed', () {
    final map = validMap()..remove(FirebasePaths.genderKey);

    expect(
      PatientProfile.fromMap(map).getLeft().toNullable()?.reason,
      ProfileFailureReason.malformed,
    );
  });

  test('a wrong type is malformed', () {
    final map = validMap()..[FirebasePaths.ageKey] = '54';

    expect(
      PatientProfile.fromMap(map).getLeft().toNullable()?.reason,
      ProfileFailureReason.malformed,
    );
  });

  test('a non-integral age is malformed', () {
    final map = validMap()..[FirebasePaths.ageKey] = 54.5;

    expect(
      PatientProfile.fromMap(map).getLeft().toNullable()?.reason,
      ProfileFailureReason.malformed,
    );
  });

  test('out-of-range values are malformed', () {
    final cases = <Map<String, Object>>[
      validMap()..[FirebasePaths.ageKey] = 17,
      validMap()..[FirebasePaths.ageKey] = 121,
      validMap()..[FirebasePaths.lastLabPtKey] = 4.9,
      validMap()..[FirebasePaths.lastLabPtKey] = 120.1,
      validMap()..[FirebasePaths.lastLabInrKey] = 0.4,
      validMap()..[FirebasePaths.lastLabInrKey] = 10.1,
    ];

    for (final map in cases) {
      expect(
        PatientProfile.fromMap(map).getLeft().toNullable()?.reason,
        ProfileFailureReason.malformed,
      );
    }
  });

  test('an unknown gender is malformed', () {
    final map = validMap()..[FirebasePaths.genderKey] = 'Other';

    expect(
      PatientProfile.fromMap(map).getLeft().toNullable()?.reason,
      ProfileFailureReason.malformed,
    );
  });

  test('an empty full name is malformed and a padded name is trimmed', () {
    final empty = validMap()..[FirebasePaths.fullNameKey] = '   ';
    expect(
      PatientProfile.fromMap(empty).getLeft().toNullable()?.reason,
      ProfileFailureReason.malformed,
    );

    final padded = validMap()..[FirebasePaths.fullNameKey] = '  Elena  ';
    expect(
      PatientProfile.fromMap(padded).getRight().toNullable()?.fullName,
      'Elena',
    );
  });

  test('a non-map value is malformed', () {
    expect(
      PatientProfile.fromMap('not a map').getLeft().toNullable()?.reason,
      ProfileFailureReason.malformed,
    );
  });
}
