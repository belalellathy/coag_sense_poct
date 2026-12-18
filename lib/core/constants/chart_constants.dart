/// Display values for the recent-readings INR chart.
abstract final class ChartConstants {
  /// Smallest INR span the chart uses before padding is added.
  static const double minimumInrSpan = 0.1;

  /// Extra range above and below the data, as a fraction of the span.
  static const double rangePaddingRatio = 0.2;

  /// Smallest padding in INR units.
  static const double minimumRangePadding = 0.05;

  /// Number of horizontal grid divisions.
  static const int gridDivisions = 4;

  /// Tolerance used to decide whether an axis value is a whole index.
  static const double axisIndexTolerance = 0.001;

  /// Dash pattern of the baseline reference line.
  static const List<int> baselineDashPattern = [4, 4];

  /// Number of x-axis ticks on the History chart.
  static const int xAxisTickCount = 5;

  /// Target number of y-axis ticks on the History chart.
  static const int yAxisTickCount = 5;

  /// Extra y-range above and below the data, as a fraction of the span.
  static const double yAxisPaddingFraction = 0.2;

  /// Smallest PT span the History chart uses before padding is added.
  static const double minimumPtSpan = 1.0;

  /// Smallest PT padding in seconds.
  static const double minimumPtRangePadding = 0.5;

  /// Decimal places used for axis tick labels.
  static const int axisTickDecimalPlaces = 1;

  /// Decimal places kept when rounding generated tick values.
  static const int tickRoundingDecimalPlaces = 6;

  /// Minimum visible share of the plot height needed for the band label.
  static const double minimumBandLabelFraction = 0.12;

  /// Horizontal touch distance, in logical pixels, that selects a point.
  static const double touchSpotThreshold = 24;

  /// Candidate nice fractions for generated axis tick steps.
  static const List<double> niceStepFractions = [1, 2, 5, 10];

  /// Fraction bounds and midpoint used when placing chart labels.
  static const double fractionMin = 0.0;
  static const double fractionMax = 1.0;
  static const double midpointFraction = 0.5;
}
