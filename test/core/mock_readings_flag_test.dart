import 'package:coag_sense_poct/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mock readings flag', () {
    test('release builds never use the mock, even with the flag', () {
      expect(resolveUseMockReadings(isReleaseMode: true, flag: true), isFalse);
    });

    test('debug builds use the mock only when the flag is true', () {
      expect(resolveUseMockReadings(isReleaseMode: false, flag: true), isTrue);
      expect(
        resolveUseMockReadings(isReleaseMode: false, flag: false),
        isFalse,
      );
    });
  });
}
