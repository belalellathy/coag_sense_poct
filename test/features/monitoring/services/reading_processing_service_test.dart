import 'package:coag_sense_poct/core/constants/coagulation_constants.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:coag_sense_poct/features/monitoring/services/inr_calculator_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/reading_processing_service.dart';
import 'package:flutter_test/flutter_test.dart';

PtReading reading(String id, double pt, int minutesAgo) {
  return PtReading(
    id: id,
    ptSeconds: pt,
    timestamp: DateTime.utc(
      2026,
      12,
      7,
      16,
      15,
    ).subtract(Duration(minutes: minutesAgo)),
  );
}

void main() {
  const service = ReadingProcessingService();
  const calculator = InrCalculatorService();

  test('excludes invalid PT readings and keeps the bounds inclusive', () {
    final result = service.process([
      reading('low-bound', CoagulationConstants.minimumPlausiblePtSeconds, 4),
      reading('high-bound', CoagulationConstants.maximumPlausiblePtSeconds, 3),
      reading('too-low', 4.99, 2),
      reading('too-high', 120.01, 1),
      reading('zero', 0, 0),
    ]);

    expect(result.readings.map((r) => r.id), ['low-bound', 'high-bound']);
    expect(result.latestWasInvalid, isTrue);
  });

  test('sorts ascending and breaks ties by key', () {
    final result = service.process([
      reading('b', 13.0, 1),
      reading('a', 12.9, 1),
      reading('newest', 13.2, 0),
    ]);

    expect(result.readings.map((r) => r.id), ['a', 'b', 'newest']);
  });

  test('computes INR with the calculator', () {
    final result = service.process([reading('r', 13.2, 0)]);

    expect(result.readings.single.inr, 1.13);
    expect(
      result.readings.single.inr,
      calculator.calculateInr(13.2).getOrElse((_) => double.nan),
    );
  });

  test('reports the latest notice only when the newest reading is invalid', () {
    final newestValid = service.process([
      reading('invalid', 0, 1),
      reading('valid', 13.2, 0),
    ]);
    expect(newestValid.latestWasInvalid, isFalse);

    final newestInvalid = service.process([
      reading('valid', 13.2, 1),
      reading('invalid', 0, 0),
    ]);
    expect(newestInvalid.latestWasInvalid, isTrue);
    expect(newestInvalid.readings.single.id, 'valid');
  });

  test('returns an empty result for no readings', () {
    final result = service.process(const []);

    expect(result.readings, isEmpty);
    expect(result.latestWasInvalid, isFalse);
  });
}
