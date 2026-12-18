import 'package:coag_sense_poct/features/monitoring/models/insight.dart';
import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/services/insights_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Insight is a lightweight value with summary and optional risk', () {
    const insight = Insight(summary: 'Stable', riskState: RiskState.normal);

    expect(insight.summary, 'Stable');
    expect(insight.riskState, RiskState.normal);
    expect(
      insight,
      const Insight(summary: 'Stable', riskState: RiskState.normal),
    );
  });

  test('NoopInsightsService returns a null insight', () async {
    const service = NoopInsightsService();
    final result = await service.analyze(
      validEntries: const [],
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );

    expect(result.isRight(), isTrue);
    expect(result.getRight().toNullable(), isNull);
  });
}
