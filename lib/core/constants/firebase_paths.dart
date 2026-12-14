/// Realtime Database path segments and builders.
///
/// Used from Phase 2 onwards; kept here so no path string is duplicated.
abstract final class FirebasePaths {
  static const String users = 'users';
  static const String profile = 'profile';
  static const String ptReadings = 'pt_readings';

  /// `users/{uid}/profile`
  static String userProfile(String uid) => '$users/$uid/$profile';

  /// `pt_readings/{uid}`
  static String userPtReadings(String uid) => '$ptReadings/$uid';
}
