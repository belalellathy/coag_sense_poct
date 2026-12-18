import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/features/monitoring/services/greeting_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final service = GreetingService(clock: () => DateTime(2026, 12, 7, 9));

  test('uses the injected clock', () {
    expect(service.greeting(), AppStrings.greetingMorning);
  });

  test('greeting boundaries', () {
    expect(
      service.greeting(at: DateTime(2026, 12, 7, 11, 59)),
      AppStrings.greetingMorning,
    );
    expect(
      service.greeting(at: DateTime(2026, 12, 7, 12)),
      AppStrings.greetingAfternoon,
    );
    expect(
      service.greeting(at: DateTime(2026, 12, 7, 16, 59)),
      AppStrings.greetingAfternoon,
    );
    expect(
      service.greeting(at: DateTime(2026, 12, 7, 17)),
      AppStrings.greetingEvening,
    );
  });

  test('extracts the first name', () {
    expect(service.firstName('Elena Rostova'), 'Elena');
    expect(service.firstName('  Elena   Rostova '), 'Elena');
    expect(service.firstName('Elena'), 'Elena');
  });
}
