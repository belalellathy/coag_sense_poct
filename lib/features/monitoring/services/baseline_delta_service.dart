import '../../../core/constants/coagulation_constants.dart';

/// Computes PT and INR deltas against the profile baseline.
///
/// Values are rounded to the display decimals so floating-point noise never
/// reaches the screen. Pure Dart.
class BaselineDeltaService {
  const BaselineDeltaService();

  /// `pt - baselinePt`, rounded to the PT display decimals.
  double ptDelta({required double pt, required double baselinePt}) {
    return _round(pt - baselinePt, CoagulationConstants.ptDisplayDecimalPlaces);
  }

  /// `inr - baselineInr`, rounded to the INR display decimals.
  double inrDelta({required double inr, required double baselineInr}) {
    return _round(inr - baselineInr, CoagulationConstants.inrDecimalPlaces);
  }

  double _round(double value, int decimalPlaces) {
    var factor = 1.0;
    for (var i = 0; i < decimalPlaces; i++) {
      factor *= 10;
    }
    return (value * factor).roundToDouble() / factor;
  }
}
