import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:coag_sense_poct/features/auth/models/patient_profile.dart';

const AuthUser testUser = AuthUser(
  uid: 'uid-1',
  email: 'elena.rostova@clinic.org',
);

const PatientProfile testProfile = PatientProfile(
  fullName: 'Elena Rostova',
  email: 'elena.rostova@clinic.org',
  age: 54,
  gender: 'Female',
  lastLabPt: 12.9,
  lastLabInr: 1.1,
  takingAnticoagulants: false,
);
