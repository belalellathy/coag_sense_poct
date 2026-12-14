import 'package:coag_sense_poct/features/auth/services/auth_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const formatter = AuthFormatter();

  test('normalizes email with trim and lowercase', () {
    expect(
      formatter.normalizeEmail('  Elena.Rostova@Clinic.ORG  '),
      'elena.rostova@clinic.org',
    );
  });

  test('normalizes an already normal email without changing it', () {
    expect(
      formatter.normalizeEmail('elena.rostova@clinic.org'),
      'elena.rostova@clinic.org',
    );
  });

  test('trims a full name but keeps its casing', () {
    expect(formatter.normalizeFullName('  Elena Rostova '), 'Elena Rostova');
  });
}
