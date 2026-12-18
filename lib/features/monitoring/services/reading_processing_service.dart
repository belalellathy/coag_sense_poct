import '../models/coagulation_reading.dart';
import '../models/pt_reading.dart';
import 'inr_calculator_service.dart';

/// Result of processing one batch of raw readings.
class ReadingProcessingResult {
  const ReadingProcessingResult({
    required this.readings,
    required this.latestWasInvalid,
  });

  /// Valid readings in ascending time order, ties broken by id.
  final List<CoagulationReading> readings;

  /// True when the newest reading in the batch produced an invalid PT.
  final bool latestWasInvalid;
}

/// Turns raw PT readings into valid readings with computed INR.
///
/// Readings that fail the PT bounds are excluded. Pure Dart: no Flutter or
/// Firebase imports.
class ReadingProcessingService {
  const ReadingProcessingService({
    this.calculator = const InrCalculatorService(),
  });

  final InrCalculatorService calculator;

  ReadingProcessingResult process(List<PtReading> rawReadings) {
    final sorted = List<PtReading>.of(rawReadings)
      ..sort((a, b) {
        final byTime = a.timestamp.compareTo(b.timestamp);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });

    final valid = <CoagulationReading>[];
    for (final reading in sorted) {
      final result = calculator.calculateInr(reading.ptSeconds);
      result.match(
        (_) {},
        (inr) => valid.add(CoagulationReading(reading: reading, inr: inr)),
      );
    }

    final latest = sorted.isEmpty ? null : sorted.last;
    final latestWasInvalid =
        latest != null && calculator.calculateInr(latest.ptSeconds).isLeft();

    return ReadingProcessingResult(
      readings: List<CoagulationReading>.unmodifiable(valid),
      latestWasInvalid: latestWasInvalid,
    );
  }
}
