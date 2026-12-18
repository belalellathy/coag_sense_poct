import 'package:coag_sense_poct/core/constants/mock_reading_constants.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/repositories/mock_pt_reading_repository.dart';
import 'package:coag_sense_poct/features/monitoring/repositories/mock_readings_store.dart';
import 'package:coag_sense_poct/features/monitoring/services/coagulation_evaluator_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/inr_calculator_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 7, 16, 15);

  test('seeds about 60 readings deterministically over 30 days', () {
    final first = MockReadingsStore(clock: () => now).snapshot();
    final second = MockReadingsStore(clock: () => now).snapshot();

    expect(first, hasLength(MockReadingConstants.seededHistoryReadingCount));
    expect(first, second);
    final oldest = first.first.timestamp;
    final newest = first.last.timestamp;
    expect(newest, now.toUtc());
    final span = newest.difference(oldest);
    expect(span.inDays, inInclusiveRange(29, 30));
    final recentCount = first
        .where(
          (reading) => !reading.timestamp.isBefore(
            now.toUtc().subtract(const Duration(hours: 3)),
          ),
        )
        .length;
    expect(recentCount, greaterThanOrEqualTo(6));
  });

  test('seeded readings include normal, clotting, bleeding and invalid', () {
    final readings = MockReadingsStore(clock: () => now).snapshot();
    const calculator = InrCalculatorService();
    const evaluator = CoagulationEvaluatorService();

    for (final takingAnticoagulants in [false, true]) {
      final risks = <RiskState>{};
      var hasInvalid = false;
      for (final reading in readings) {
        calculator
            .calculateInr(reading.ptSeconds)
            .match(
              (_) => hasInvalid = true,
              (inr) => risks.add(
                evaluator.evaluate(
                  inr: inr,
                  takingAnticoagulants: takingAnticoagulants,
                ),
              ),
            );
      }
      expect(
        risks,
        containsAll(<RiskState>[
          RiskState.normal,
          RiskState.clotting,
          RiskState.bleeding,
        ]),
      );
      expect(hasInvalid, isTrue);
    }
  });

  test(
    'appends notify both repository methods and cleanup stops the timer',
    () async {
      final store = MockReadingsStore(
        clock: () => now,
        interval: const Duration(milliseconds: 20),
      );
      final repository = MockPtReadingRepository(store: store);
      final since = now.toUtc().subtract(const Duration(days: 30));

      final latestEmissions = <List<PtReading>>[];
      final sinceEmissions = <List<PtReading>>[];
      final latestSub = repository
          .watchLatestReadings('uid')
          .listen((result) => result.match((_) {}, latestEmissions.add));
      final sinceSub = repository
          .watchReadingsSince('uid', since)
          .listen((result) => result.match((_) {}, sinceEmissions.add));

      expect(repository.hasActiveTimer, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 2));
      expect(latestEmissions, hasLength(1));
      expect(sinceEmissions, hasLength(1));

      await Future<void>.delayed(const Duration(milliseconds: 70));
      expect(latestEmissions.length, greaterThan(1));
      expect(sinceEmissions.length, greaterThan(1));

      final latestLive = latestEmissions.last
          .where((reading) => reading.id.startsWith('mock-live-'))
          .toList();
      final sinceLive = sinceEmissions.last
          .where((reading) => reading.id.startsWith('mock-live-'))
          .toList();
      expect(latestLive, isNotEmpty);
      expect(sinceLive, isNotEmpty);
      expect(latestLive.last.id, sinceLive.last.id);

      await latestSub.cancel();
      expect(repository.hasActiveTimer, isTrue);
      await sinceSub.cancel();
      expect(repository.hasActiveTimer, isFalse);
    },
  );
}
