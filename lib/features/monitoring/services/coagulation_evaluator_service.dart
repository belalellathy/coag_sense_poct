import '../../../core/constants/coagulation_constants.dart';
import '../models/risk_state.dart';

/// Classifies an INR value against the centralized reference ranges.
///
/// The Normal range is inclusive at both ends. Below it is clotting risk and
/// above it is bleeding risk. The INR is rounded before comparison.
///
/// Extension point: future AI prediction logic plugs in here. It is not
/// implemented in this phase, and no AI UI or wording is added.
class CoagulationEvaluatorService {
  const CoagulationEvaluatorService();

  RiskState evaluate({
    required double inr,
    required bool takingAnticoagulants,
  }) {
    final rounded = _round(inr);
    final minimum = takingAnticoagulants
        ? CoagulationConstants.anticoagulatedInrMinimum
        : CoagulationConstants.normalInrMinimum;
    final maximum = takingAnticoagulants
        ? CoagulationConstants.anticoagulatedInrMaximum
        : CoagulationConstants.normalInrMaximum;

    if (rounded < minimum) {
      return RiskState.clotting;
    }
    if (rounded > maximum) {
      return RiskState.bleeding;
    }
    return RiskState.normal;
  }

  double _round(double value) {
    final factor = _factor(CoagulationConstants.inrDecimalPlaces);
    return (value * factor).roundToDouble() / factor;
  }

  double _factor(int decimalPlaces) {
    var factor = 1.0;
    for (var i = 0; i < decimalPlaces; i++) {
      factor *= 10;
    }
    return factor;
  }
}
