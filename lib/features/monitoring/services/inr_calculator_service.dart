import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';

import '../../../core/constants/coagulation_constants.dart';
import '../../../core/error/failures.dart';

/// Computes INR from a PT reading in seconds.
///
/// `INR = (PT / PT_ref) ^ ISI`
///
/// Pure Dart: no Flutter or Firebase dependencies. Clinical constants are
/// injected through the constructor (defaulting to [CoagulationConstants]) so
/// patient-specific calibration can be supplied later.
///
/// Extension point: future AI prediction logic will be called from here. It is
/// not implemented in this phase.
class InrCalculatorService {
  const InrCalculatorService({
    this.ptReferenceSeconds = CoagulationConstants.ptReferenceSeconds,
    this.isi = CoagulationConstants.isi,
    this.minimumPlausiblePtSeconds =
        CoagulationConstants.minimumPlausiblePtSeconds,
    this.maximumPlausiblePtSeconds =
        CoagulationConstants.maximumPlausiblePtSeconds,
    this.inrDecimalPlaces = CoagulationConstants.inrDecimalPlaces,
  }) : assert(ptReferenceSeconds > 0, 'PT reference must be positive');

  /// Reference prothrombin time for the calibrated baseline.
  final double ptReferenceSeconds;

  /// International Sensitivity Index of the reagent lot.
  final double isi;

  /// Inclusive lower bound of a plausible PT reading, in seconds.
  final double minimumPlausiblePtSeconds;

  /// Inclusive upper bound of a plausible PT reading, in seconds.
  final double maximumPlausiblePtSeconds;

  /// Number of decimal places results are rounded to.
  final int inrDecimalPlaces;

  /// Returns the rounded INR, or [InvalidPtFailure] for an implausible reading.
  Either<Failure, double> calculateInr(double ptSeconds) {
    if (!ptSeconds.isFinite) {
      return Left(
        InvalidPtFailure(
          ptSeconds: ptSeconds,
          message: 'PT reading must be a finite number of seconds.',
        ),
      );
    }
    if (ptSeconds <= 0) {
      return Left(
        InvalidPtFailure(
          ptSeconds: ptSeconds,
          message: 'PT reading must be greater than 0 seconds.',
        ),
      );
    }
    if (ptSeconds < minimumPlausiblePtSeconds ||
        ptSeconds > maximumPlausiblePtSeconds) {
      return Left(
        InvalidPtFailure(
          ptSeconds: ptSeconds,
          message:
              'PT reading must be between '
              '${_formatBound(minimumPlausiblePtSeconds)} and '
              '${_formatBound(maximumPlausiblePtSeconds)} seconds.',
        ),
      );
    }

    final rawInr = math.pow(ptSeconds / ptReferenceSeconds, isi).toDouble();
    return Right(_round(rawInr));
  }

  double _round(double value) {
    final factor = math.pow(10, inrDecimalPlaces).toDouble();
    return (value * factor).roundToDouble() / factor;
  }

  String _formatBound(double value) {
    final text = value.toString();
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
}
