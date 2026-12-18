import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/services/coagulation_evaluator_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = CoagulationEvaluatorService();

  group('without anticoagulants (0.8 to 1.2 inclusive)', () {
    test('both boundaries are normal', () {
      expect(
        service.evaluate(inr: 0.8, takingAnticoagulants: false),
        RiskState.normal,
      );
      expect(
        service.evaluate(inr: 1.2, takingAnticoagulants: false),
        RiskState.normal,
      );
    });

    test('values outside the range are clotting or bleeding', () {
      expect(
        service.evaluate(inr: 0.79, takingAnticoagulants: false),
        RiskState.clotting,
      );
      expect(
        service.evaluate(inr: 1.21, takingAnticoagulants: false),
        RiskState.bleeding,
      );
    });
  });

  group('with anticoagulants (2.0 to 3.0 inclusive)', () {
    test('both boundaries are normal', () {
      expect(
        service.evaluate(inr: 2.0, takingAnticoagulants: true),
        RiskState.normal,
      );
      expect(
        service.evaluate(inr: 3.0, takingAnticoagulants: true),
        RiskState.normal,
      );
    });

    test('values outside the range are clotting or bleeding', () {
      expect(
        service.evaluate(inr: 1.99, takingAnticoagulants: true),
        RiskState.clotting,
      );
      expect(
        service.evaluate(inr: 3.01, takingAnticoagulants: true),
        RiskState.bleeding,
      );
    });

    test('a normal non-anticoagulant INR is clotting on therapy', () {
      expect(
        service.evaluate(inr: 1.15, takingAnticoagulants: true),
        RiskState.clotting,
      );
    });
  });

  group('rounding happens before comparison', () {
    test('1.204 rounds to 1.20 and is normal', () {
      expect(
        service.evaluate(inr: 1.204, takingAnticoagulants: false),
        RiskState.normal,
      );
    });

    test('2.004 rounds to 2.00 and is normal on therapy', () {
      expect(
        service.evaluate(inr: 2.004, takingAnticoagulants: true),
        RiskState.normal,
      );
    });

    test('3.006 rounds to 3.01 and is bleeding on therapy', () {
      expect(
        service.evaluate(inr: 3.006, takingAnticoagulants: true),
        RiskState.bleeding,
      );
    });
  });
}
