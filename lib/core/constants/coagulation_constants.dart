/// Clinical constants for the PT/INR calculation.
///
/// This is the only place these numbers may be defined. The calculator receives
/// them through its constructor, so patient-specific calibration can replace the
/// temporary defaults later without touching calculation code.
abstract final class CoagulationConstants {
  /// Reference prothrombin time in seconds.
  // TEMPORARY: testing default, update later
  static const double ptReferenceSeconds = 11.73;

  /// International Sensitivity Index of the reagent lot.
  // TEMPORARY: testing default, update later
  static const double isi = 1.0;

  /// Lowest physiologically plausible PT reading, in seconds.
  // TEMPORARY: testing default, update later
  static const double minimumPlausiblePtSeconds = 5.0;

  /// Highest physiologically plausible PT reading, in seconds.
  // TEMPORARY: testing default, update later
  static const double maximumPlausiblePtSeconds = 120.0;

  /// Number of decimal places an INR result is rounded to.
  // TEMPORARY: testing default, update later
  static const int inrDecimalPlaces = 2;

  /// Lowest accepted baseline INR for profile setup.
  // TEMPORARY: testing default, update later
  static const double minimumBaselineInr = 0.5;

  /// Highest accepted baseline INR for profile setup.
  // TEMPORARY: testing default, update later
  static const double maximumBaselineInr = 10.0;

  // Display-only reference ranges shown as helper text. Never used in
  // calculations or validation.
  static const double referencePtMinimumSeconds = 11.0;
  static const double referencePtMaximumSeconds = 13.5;
  static const double referenceInrMinimum = 0.8;
  static const double referenceInrMaximum = 1.2;
  static const double therapeuticInrMinimum = 2.0;
  static const double therapeuticInrMaximum = 3.0;
}
