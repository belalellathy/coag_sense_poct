import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_entry_service.dart';
import 'package:flutter_test/flutter_test.dart';

PtReading reading({
  required String id,
  required double pt,
  DateTime? timestamp,
}) {
  return PtReading(
    id: id,
    ptSeconds: pt,
    timestamp: (timestamp ?? DateTime.utc(2026, 12, 7, 10)).toUtc(),
  );
}

void main() {
  const service = HistoryEntryService();

  test('invalid entries are kept with raw PT, null INR and null risk', () {
    final entries = service.classify([
      reading(id: 'bad-low', pt: 4.99),
      reading(id: 'bad-zero', pt: 0),
    ], takingAnticoagulants: false);

    expect(entries, hasLength(2));
    for (final entry in entries) {
      expect(entry.isValid, isFalse);
      expect(entry.inr, isNull);
      expect(entry.riskState, isNull);
    }
    final zero = entries.firstWhere((entry) => entry.id == 'bad-zero');
    expect(zero.ptSeconds, 0);
    expect(zero.timestamp, DateTime.utc(2026, 12, 7, 10));
  });

  test('PT bounds 5.0 and 120.0 are valid and inclusive', () {
    final entries = service.classify([
      reading(id: 'min', pt: 5.0),
      reading(id: 'max', pt: 120.0),
    ], takingAnticoagulants: false);

    expect(entries, hasLength(2));
    expect(entries.every((entry) => entry.isValid), isTrue);
    expect(entries.every((entry) => entry.inr != null), isTrue);
    expect(entries.every((entry) => entry.riskState != null), isTrue);
  });

  test('classifies risk states with the anticoagulation setting', () {
    final off = service.classify([
      reading(id: 'normal', pt: 13.2),
    ], takingAnticoagulants: false);
    final on = service.classify([
      reading(id: 'normal', pt: 13.2),
    ], takingAnticoagulants: true);

    expect(off.single.riskState, RiskState.normal);
    expect(on.single.riskState, RiskState.clotting);
  });

  test('sorts newest first with stable tie-breaker by id', () {
    final entries = service.classify([
      reading(id: 'a', pt: 13.0, timestamp: DateTime.utc(2026, 12, 7, 10)),
      reading(id: 'c', pt: 13.0, timestamp: DateTime.utc(2026, 12, 7, 12)),
      reading(id: 'b', pt: 13.0, timestamp: DateTime.utc(2026, 12, 7, 12)),
      reading(id: 'old', pt: 13.0, timestamp: DateTime.utc(2026, 12, 6, 12)),
    ], takingAnticoagulants: false);

    expect(entries.map((entry) => entry.id), ['c', 'b', 'a', 'old']);
  });

  test('never duplicates or drops readings', () {
    final entries = service.classify([
      reading(id: 'one', pt: 13.0),
      reading(id: 'one', pt: 13.0),
      reading(id: 'two', pt: 0),
      reading(id: 'three', pt: 25.0),
    ], takingAnticoagulants: false);

    expect(entries, hasLength(3));
    expect(entries.map((entry) => entry.id).toSet(), {'one', 'two', 'three'});
    expect(entries.where((entry) => !entry.isValid), hasLength(1));
  });
}
