import 'dart:math' as math;

import 'package:coag_sense_poct/core/constants/coagulation_constants.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/monitoring/services/inr_calculator_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Expected INR derived from the centralized constants (never from placeholder
/// literals) so the test follows any future change to the defaults.
double expectedInr(
  double ptSeconds, {
  double ptReference = CoagulationConstants.ptReferenceSeconds,
  double isi = CoagulationConstants.isi,
  int decimals = CoagulationConstants.inrDecimalPlaces,
}) {
  final raw = math.pow(ptSeconds / ptReference, isi).toDouble();
  final factor = math.pow(10, decimals).toDouble();
  return (raw * factor).roundToDouble() / factor;
}

void main() {
  const service = InrCalculatorService();

  group('InrCalculatorService — valid readings', () {
    test('typical PT returns the rounded INR from centralized constants', () {
      const ptSeconds = 13.2;

      final result = service.calculateInr(ptSeconds);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse((_) => double.nan), expectedInr(ptSeconds));
    });

    test('hand-calculated example: 23.46 s at 11.73 s reference is 2.00', () {
      final result = service.calculateInr(23.46);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse((_) => double.nan), 2.0);
    });

    test('rounds to the centralized number of decimal places', () {
      const ptSeconds = 15.0;
      final value = service
          .calculateInr(ptSeconds)
          .getOrElse((_) => double.nan);

      expect(value, expectedInr(ptSeconds));
      expect(
        value.toStringAsFixed(CoagulationConstants.inrDecimalPlaces),
        '1.28',
      );
    });
  });

  group('InrCalculatorService — invalid readings', () {
    for (final ptSeconds in <double>[
      0,
      -1,
      double.nan,
      double.infinity,
      double.negativeInfinity,
      4.99,
      120.01,
    ]) {
      test('rejects $ptSeconds with InvalidPtFailure', () {
        final result = service.calculateInr(ptSeconds);

        expect(result.isLeft(), isTrue);
        result.match(
          (failure) {
            expect(failure, isA<InvalidPtFailure>());
            expect(failure.message, isNotEmpty);
            if (ptSeconds.isFinite) {
              expect((failure as InvalidPtFailure).ptSeconds, ptSeconds);
            }
          },
          (_) => fail('Expected a failure for PT $ptSeconds'),
        );
      });
    }
  });

  group('InrCalculatorService — bounds are inclusive', () {
    test('minimum plausible PT returns Right', () {
      final result = service.calculateInr(
        CoagulationConstants.minimumPlausiblePtSeconds,
      );

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse((_) => double.nan),
        expectedInr(CoagulationConstants.minimumPlausiblePtSeconds),
      );
    });

    test('maximum plausible PT returns Right', () {
      final result = service.calculateInr(
        CoagulationConstants.maximumPlausiblePtSeconds,
      );

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse((_) => double.nan),
        expectedInr(CoagulationConstants.maximumPlausiblePtSeconds),
      );
    });
  });

  group('InrCalculatorService — injected constants', () {
    test('changing the reference PT changes the result', () {
      const custom = InrCalculatorService(ptReferenceSeconds: 10);
      final ptSeconds = CoagulationConstants.ptReferenceSeconds * 2;

      expect(
        custom.calculateInr(ptSeconds).getOrElse((_) => double.nan),
        expectedInr(ptSeconds, ptReference: 10),
      );
      expect(
        service.calculateInr(ptSeconds).getOrElse((_) => double.nan),
        isNot(expectedInr(ptSeconds, ptReference: 10)),
      );
    });

    test('changing the ISI changes the result', () {
      const custom = InrCalculatorService(isi: 2);
      const ptSeconds = 23.46;

      expect(
        custom.calculateInr(ptSeconds).getOrElse((_) => double.nan),
        4.0,
      );
    });

    test('changing the decimal places changes rounding', () {
      const custom = InrCalculatorService(inrDecimalPlaces: 1);

      expect(
        custom.calculateInr(15).getOrElse((_) => double.nan),
        expectedInr(15, decimals: 1),
      );
    });

    test('changing the plausibility bounds changes validation', () {
      const custom = InrCalculatorService(minimumPlausiblePtSeconds: 10);

      expect(custom.calculateInr(9.99).isLeft(), isTrue);
      expect(custom.calculateInr(10).isRight(), isTrue);
    });
  });
}
