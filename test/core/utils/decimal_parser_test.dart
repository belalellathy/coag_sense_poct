import 'package:coag_sense_poct/core/utils/decimal_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DecimalParser — accepted values', () {
    test('parses a dot decimal separator', () {
      expect(DecimalParser.parse('12.9'), 12.9);
    });

    test('parses a comma decimal separator', () {
      expect(DecimalParser.parse('12,9'), 12.9);
    });

    test('trims surrounding whitespace', () {
      expect(DecimalParser.parse('  1.15  '), 1.15);
    });

    test('parses integers', () {
      expect(DecimalParser.parse('10'), 10);
    });
  });

  group('DecimalParser — rejected values', () {
    for (final input in <String>[
      '',
      '   ',
      'abc',
      'NaN',
      'Infinity',
      '-Infinity',
      '-1',
      '+1',
      '1.2.3',
      '1,2,3',
      '1e3',
      '.5',
      '1.',
      '5 %',
      '١٢.٥',
    ]) {
      test('rejects "$input"', () {
        expect(DecimalParser.parse(input), isNull);
      });
    }
  });
}
