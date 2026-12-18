import 'package:coag_sense_poct/core/constants/mock_reading_constants.dart';
import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/repositories/mock_pt_reading_repository.dart';
import 'package:coag_sense_poct/features/monitoring/services/coagulation_evaluator_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/inr_calculator_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initial readings cover risk states and are ascending', () async {
    final repository = MockPtReadingRepository(
      clock: () => DateTime(2026, 1, 1),
    );

    final emissions = await repository
        .watchLatestReadings('uid')
        .take(1)
        .toList();

    final readings = emissions.single.getOrElse(
      (_) => throw StateError('expected readings'),
    );
    expect(readings, hasLength(MockReadingConstants.readingsPerEmission));
    expect(
      readings.map((reading) => reading.ptSeconds),
      MockReadingConstants.initialPtValues,
    );
    for (var i = 1; i < readings.length; i++) {
      expect(readings[i].timestamp.isAfter(readings[i - 1].timestamp), isTrue);
    }

    const evaluator = CoagulationEvaluatorService();
    const calculator = InrCalculatorService();
    for (final takingAnticoagulants in [false, true]) {
      final risks = <RiskState>{};
      var hasInvalidReading = false;
      for (final reading in readings) {
        calculator
            .calculateInr(reading.ptSeconds)
            .match(
              (_) => hasInvalidReading = true,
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
      expect(hasInvalidReading, isTrue);
    }
  });

  test(
    'cycles through normal, clotting, bleeding and invalid readings',
    () async {
      final repository = MockPtReadingRepository(
        clock: () => DateTime(2026, 1, 1),
        interval: const Duration(milliseconds: 1),
      );

      final emissions = await repository
          .watchLatestReadings('uid')
          .take(9)
          .timeout(const Duration(seconds: 5))
          .toList();

      expect(emissions, hasLength(9));
      for (final emission in emissions) {
        final readings = emission.getOrElse(
          (_) => throw StateError('expected readings'),
        );
        expect(readings, hasLength(MockReadingConstants.readingsPerEmission));
      }

      final lastValues = emissions.map((emission) {
        final readings = emission.getOrElse(
          (_) => throw StateError('expected readings'),
        );
        return readings.last.ptSeconds;
      }).toList();

      expect(lastValues, containsAll(MockReadingConstants.scriptedPtValues));
      // After the invalid value the scripted sequence restarts.
      expect(
        lastValues[MockReadingConstants.scriptedPtValues.length + 1],
        MockReadingConstants.scriptedPtValues.first,
      );

      const evaluator = CoagulationEvaluatorService();
      const calculator = InrCalculatorService();
      for (final takingAnticoagulants in [false, true]) {
        final risks = <RiskState>{};
        for (final value in lastValues) {
          calculator
              .calculateInr(value)
              .match(
                (_) {},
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
      }
    },
  );

  test('stops its timer when the stream is cancelled', () async {
    final repository = MockPtReadingRepository(
      clock: () => DateTime(2026, 1, 1),
      interval: const Duration(milliseconds: 1),
    );

    final subscription = repository.watchLatestReadings('uid').listen((_) {});
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(repository.hasActiveTimer, isTrue);

    await subscription.cancel();
    expect(repository.hasActiveTimer, isFalse);
  });
}
