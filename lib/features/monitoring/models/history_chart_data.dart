import 'package:equatable/equatable.dart';

import 'chart_point.dart';

/// One x-axis tick with its formatted label.
class ChartAxisTick extends Equatable {
  const ChartAxisTick({required this.value, required this.label});

  final double value;
  final String label;

  @override
  List<Object?> get props => [value, label];
}

/// Everything the History chart needs to render. Computed by the service.
class HistoryChartData extends Equatable {
  const HistoryChartData({
    required this.points,
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
    required this.yTicks,
    required this.xTicks,
    required this.baseline,
    this.normalBandMin,
    this.normalBandMax,
  });

  /// Valid points in ascending time order.
  final List<ChartPoint> points;

  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;

  /// Y-axis tick values.
  final List<double> yTicks;

  /// X-axis tick positions with preformatted labels.
  final List<ChartAxisTick> xTicks;

  /// Profile baseline for the selected metric.
  final double baseline;

  /// Normal INR band bounds; null for PT.
  final double? normalBandMin;
  final double? normalBandMax;

  bool get hasNormalBand => normalBandMin != null && normalBandMax != null;

  /// Spacing between consecutive x ticks, if there are two or more.
  double? get xTickInterval =>
      xTicks.length > 1 ? xTicks[1].value - xTicks[0].value : null;

  /// Spacing between consecutive y ticks, if there are two or more.
  double? get yTickInterval => yTicks.length > 1 ? yTicks[1] - yTicks[0] : null;

  @override
  List<Object?> get props => [
    points,
    xMin,
    xMax,
    yMin,
    yMax,
    yTicks,
    xTicks,
    baseline,
    normalBandMin,
    normalBandMax,
  ];
}
