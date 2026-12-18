import '../../../core/constants/app_strings.dart';
import '../../../core/constants/coagulation_constants.dart';
import '../../../core/constants/profile_constants.dart';
import '../../../core/utils/decimal_parser.dart';

/// Validates patient profile and authentication form fields.
///
/// Pure Dart: no Flutter or Firebase imports. Each method returns a
/// user-facing error string or `null` when the value is valid. All numbers and
/// labels come from the centralized constants and strings.
class ProfileValidationService {
  const ProfileValidationService();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String? validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !_emailPattern.hasMatch(trimmed)) {
      return AppStrings.invalidEmail;
    }
    if (trimmed.length > ProfileConstants.emailMaxLength) {
      return AppStrings.emailTooLong(ProfileConstants.emailMaxLength);
    }
    return null;
  }

  String? validateSignInPassword(String password) {
    if (password.isEmpty) {
      return AppStrings.signInPasswordRequired;
    }
    return null;
  }

  String? validateSignUpPassword(String password) {
    if (password.length < ProfileConstants.minimumPasswordLength) {
      return AppStrings.weakPassword;
    }
    return null;
  }

  String? validateFullName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return AppStrings.fullNameRequired;
    }
    if (trimmed.length > ProfileConstants.maximumFullNameLength) {
      return AppStrings.fullNameTooLong(ProfileConstants.maximumFullNameLength);
    }
    return null;
  }

  String? validateAge(String age) {
    final trimmed = age.trim();
    final value = int.tryParse(trimmed);
    if (value == null ||
        value < ProfileConstants.minimumAge ||
        value > ProfileConstants.maximumAge) {
      return AppStrings.ageRangeError(
        ProfileConstants.minimumAge,
        ProfileConstants.maximumAge,
      );
    }
    return null;
  }

  String? validateGender(String? gender) {
    if (gender == null || !ProfileConstants.allowedGenders.contains(gender)) {
      return AppStrings.genderRequired;
    }
    return null;
  }

  String? validateBaselinePt(String input) {
    final value = DecimalParser.parse(input);
    if (value == null) {
      return input.trim().isEmpty
          ? AppStrings.ptRequired
          : AppStrings.ptRangeError(
              _formatDecimal(CoagulationConstants.minimumPlausiblePtSeconds),
              _formatDecimal(CoagulationConstants.maximumPlausiblePtSeconds),
            );
    }
    if (value < CoagulationConstants.minimumPlausiblePtSeconds ||
        value > CoagulationConstants.maximumPlausiblePtSeconds) {
      return AppStrings.ptRangeError(
        _formatDecimal(CoagulationConstants.minimumPlausiblePtSeconds),
        _formatDecimal(CoagulationConstants.maximumPlausiblePtSeconds),
      );
    }
    return null;
  }

  String? validateBaselineInr(String input) {
    final value = DecimalParser.parse(input);
    if (value == null) {
      return input.trim().isEmpty
          ? AppStrings.inrRequired
          : AppStrings.inrRangeError(
              _formatDecimal(CoagulationConstants.minimumBaselineInr),
              _formatDecimal(CoagulationConstants.maximumBaselineInr),
            );
    }
    if (value < CoagulationConstants.minimumBaselineInr ||
        value > CoagulationConstants.maximumBaselineInr) {
      return AppStrings.inrRangeError(
        _formatDecimal(CoagulationConstants.minimumBaselineInr),
        _formatDecimal(CoagulationConstants.maximumBaselineInr),
      );
    }
    return null;
  }

  String _formatDecimal(double value) => value.toStringAsFixed(1);
}
