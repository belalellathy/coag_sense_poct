/// Realtime Database path segments, key names and builders.
///
/// Used from Phase 2 onwards; kept here so no path or key string is duplicated.
abstract final class FirebasePaths {
  static const String users = 'users';
  static const String profile = 'profile';
  static const String ptReadings = 'pt_readings';

  /// Realtime Database connection flag path.
  static const String connectedInfo = '.info/connected';

  /// `users/{uid}/profile`
  static String userProfile(String uid) => '$users/$uid/$profile';

  /// `pt_readings/{uid}`
  static String userPtReadings(String uid) => '$ptReadings/$uid';

  // Profile keys. The set is fixed: no other profile keys are written.
  static const String fullNameKey = 'fullName';
  static const String emailKey = 'email';
  static const String ageKey = 'age';
  static const String genderKey = 'gender';
  static const String lastLabPtKey = 'lastLabPt';
  static const String lastLabInrKey = 'lastLabInr';
  static const String takingAnticoagulantsKey = 'takingAnticoagulants';

  // PT reading keys. A stored `inr` value may exist; the app ignores it and
  // always computes INR from `pt`.
  static const String ptKey = 'pt';
  static const String timestampKey = 'timestamp';
  static const String impedanceKey = 'impedance';
  static const String storedInrKey = 'inr';
}
