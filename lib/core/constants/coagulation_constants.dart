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

  /// Normal INR range for a patient who does not take anticoagulants.
  // TEMPORARY: testing default, update later
  static const double normalInrMinimum = 0.8;

  // TEMPORARY: testing default, update later
  static const double normalInrMaximum = 1.2;

  /// Normal INR range for a patient on anticoagulant therapy.
  // TEMPORARY: testing default, update later
  static const double anticoagulatedInrMinimum = 2.0;

  // TEMPORARY: testing default, update later
  static const double anticoagulatedInrMaximum = 3.0;

  /// A reading is shown as live while it is younger than this.
  // TEMPORARY: testing default, update later
  static const int liveReadingMaxAgeMinutes = 10;

  /// Number of valid readings used for the recent-readings card.
  // TEMPORARY: testing default, update later
  static const int recentReadingsCount = 5;

  /// How often the controller re-checks the live badge without new data.
  // TEMPORARY: testing default, update later
  static const Duration liveBadgeRefreshInterval = Duration(seconds: 30);

  /// Decimal places used to display PT values and PT deltas.
  // TEMPORARY: testing default, update later
  static const int ptDisplayDecimalPlaces = 1;
}
