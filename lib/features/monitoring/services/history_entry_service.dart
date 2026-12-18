import '../models/history_entry.dart';
import '../models/pt_reading.dart';
import 'coagulation_evaluator_service.dart';
import 'inr_calculator_service.dart';

/// Classifies raw readings into [HistoryEntry] values.
///
/// Valid PT bounds are the inclusive bounds of [InrCalculatorService].
/// Invalid entries are kept with null INR and null risk. Entries are returned
/// newest first, with ties broken by id, without duplicates. Pure Dart.
class HistoryEntryService {
  const HistoryEntryService({
    this.calculator = const InrCalculatorService(),
    this.evaluator = const CoagulationEvaluatorService(),
  });

  final InrCalculatorService calculator;
  final CoagulationEvaluatorService evaluator;

  List<HistoryEntry> classify(
    List<PtReading> readings, {
    required bool takingAnticoagulants,
  }) {
    final unique = <String, PtReading>{};
    for (final reading in readings) {
      unique.putIfAbsent(reading.id, () => reading);
    }

    final entries = <HistoryEntry>[];
    for (final reading in unique.values) {
      final double? inr = calculator
          .calculateInr(reading.ptSeconds)
          .fold((_) => null, (value) => value);
      entries.add(
        HistoryEntry(
          id: reading.id,
          timestamp: reading.timestamp.toUtc(),
          ptSeconds: reading.ptSeconds,
          inr: inr,
          riskState: inr == null
              ? null
              : evaluator.evaluate(
                  inr: inr,
                  takingAnticoagulants: takingAnticoagulants,
                ),
          isValid: inr != null,
        ),
      );
    }

    entries.sort((a, b) {
      final byTime = b.timestamp.compareTo(a.timestamp);
      return byTime != 0 ? byTime : b.id.compareTo(a.id);
    });
    return List<HistoryEntry>.unmodifiable(entries);
  }
}
