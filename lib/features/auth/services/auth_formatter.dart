/// Normalizes user input in one place.
class AuthFormatter {
  const AuthFormatter();

  /// Trims and lowercases an email address.
  ///
  /// Used by sign-in, sign-up, profile saving and password reset.
  String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Trims a display name without changing its casing.
  String normalizeFullName(String fullName) => fullName.trim();
}
