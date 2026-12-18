import 'package:coag_sense_poct/features/monitoring/services/baseline_delta_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = BaselineDeltaService();

  test('PT delta removes floating-point noise', () {
    expect(service.ptDelta(pt: 13.2, baselinePt: 12.9), 0.3);
    expect(service.ptDelta(pt: 12.9, baselinePt: 13.2), -0.3);
  });

  test('INR delta removes floating-point noise', () {
    expect(service.inrDelta(inr: 1.15, baselineInr: 1.10), 0.05);
    expect(service.inrDelta(inr: 1.10, baselineInr: 1.15), -0.05);
  });

  test('a zero delta is positive zero', () {
    expect(service.ptDelta(pt: 12.9, baselinePt: 12.9), 0.0);
    expect(service.inrDelta(inr: 1.10, baselineInr: 1.10), 0.0);
  });
}
