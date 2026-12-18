/// Patient profile validation bounds.
///
/// The same numbers are used by the Realtime Database rules; keep
/// `database.rules.json` in sync with these values.
abstract final class ProfileConstants {
  static const int minimumAge = 18;
  static const int maximumAge = 120;
  static const int minimumPasswordLength = 6;
  static const int maximumFullNameLength = 100;
  static const int emailMaxLength = 254;

  static const String genderMale = 'Male';
  static const String genderFemale = 'Female';
  static const String genderPreferNotToSay = 'Prefer not to say';

  /// The only accepted gender values, in display order.
  static const List<String> allowedGenders = [
    genderMale,
    genderFemale,
    genderPreferNotToSay,
  ];
}
