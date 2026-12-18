import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/constants/profile_constants.dart';
import 'package:coag_sense_poct/features/auth/services/profile_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';

String _emailOfLength(int length) {
  const domain = '@clinic.org';
  return '${'a' * (length - domain.length)}$domain';
}

void main() {
  const service = ProfileValidationService();

  group('email', () {
    test('accepts a valid address with surrounding spaces', () {
      expect(service.validateEmail(' elena@clinic.org '), isNull);
    });

    for (final email in <String>[
      '',
      '   ',
      'elena',
      'elena@',
      '@clinic.org',
      'a@b',
      'a b@c.org',
    ]) {
      test('rejects "$email"', () {
        expect(service.validateEmail(email), AppStrings.invalidEmail);
      });
    }

    test('accepts exactly the maximum length', () {
      final email = _emailOfLength(ProfileConstants.emailMaxLength);

      expect(email.length, ProfileConstants.emailMaxLength);
      expect(service.validateEmail(email), isNull);
    });

    test('rejects one character over the maximum', () {
      final email = _emailOfLength(ProfileConstants.emailMaxLength + 1);

      expect(
        service.validateEmail(email),
        AppStrings.emailTooLong(ProfileConstants.emailMaxLength),
      );
    });
  });

  group('password', () {
    test('sign-in requires a non-empty password', () {
      expect(
        service.validateSignInPassword(''),
        AppStrings.signInPasswordRequired,
      );
      expect(service.validateSignInPassword('x'), isNull);
    });

    test('sign-up accepts 6 characters and rejects 5', () {
      expect(service.validateSignUpPassword('12345'), AppStrings.weakPassword);
      expect(service.validateSignUpPassword('123456'), isNull);
    });
  });

  group('full name', () {
    test('rejects empty and whitespace-only names', () {
      expect(service.validateFullName(''), AppStrings.fullNameRequired);
      expect(service.validateFullName('   '), AppStrings.fullNameRequired);
    });

    test('accepts exactly the maximum length', () {
      final name = 'a' * ProfileConstants.maximumFullNameLength;
      expect(service.validateFullName(name), isNull);
    });

    test('rejects one character over the maximum', () {
      final name = 'a' * (ProfileConstants.maximumFullNameLength + 1);
      expect(
        service.validateFullName(name),
        AppStrings.fullNameTooLong(ProfileConstants.maximumFullNameLength),
      );
    });
  });

  group('age', () {
    test('accepts both boundaries', () {
      expect(service.validateAge('18'), isNull);
      expect(service.validateAge('120'), isNull);
    });

    for (final age in <String>['17', '121', '54.5', '54,5', 'abc', '', '-20']) {
      test('rejects "$age"', () {
        expect(
          service.validateAge(age),
          AppStrings.ageRangeError(
            ProfileConstants.minimumAge,
            ProfileConstants.maximumAge,
          ),
        );
      });
    }
  });

  group('gender', () {
    test('accepts each allowed value', () {
      for (final gender in ProfileConstants.allowedGenders) {
        expect(service.validateGender(gender), isNull);
      }
    });

    test('rejects null and unknown values', () {
      expect(service.validateGender(null), AppStrings.genderRequired);
      expect(service.validateGender('Other'), AppStrings.genderRequired);
    });
  });

  group('baseline PT', () {
    test('accepts 5.0, 120.0 and a comma decimal', () {
      expect(service.validateBaselinePt('5.0'), isNull);
      expect(service.validateBaselinePt('120.0'), isNull);
      expect(service.validateBaselinePt('12,9'), isNull);
    });

    for (final value in <String>['4.99', '120.01', 'abc', '-1']) {
      test('rejects "$value"', () {
        expect(service.validateBaselinePt(value), isNotNull);
      });
    }

    test('uses the required message for empty input', () {
      expect(service.validateBaselinePt(''), AppStrings.ptRequired);
    });
  });

  group('baseline INR', () {
    test('accepts 0.5, 10.0 and a comma decimal', () {
      expect(service.validateBaselineInr('0.5'), isNull);
      expect(service.validateBaselineInr('10.0'), isNull);
      expect(service.validateBaselineInr('1,15'), isNull);
    });

    for (final value in <String>['0.49', '10.01', 'abc', '-1']) {
      test('rejects "$value"', () {
        expect(service.validateBaselineInr(value), isNotNull);
      });
    }

    test('uses the required message for empty input', () {
      expect(service.validateBaselineInr(''), AppStrings.inrRequired);
    });
  });
}
