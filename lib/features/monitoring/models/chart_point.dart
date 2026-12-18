import 'package:equatable/equatable.dart';

import 'history_entry.dart';

/// One plotted History chart point.
class ChartPoint extends Equatable {
  const ChartPoint({required this.x, required this.y, required this.entry});

  /// Epoch milliseconds as a double, matching the chart x-axis.
  final double x;

  /// Metric value: INR or PT seconds.
  final double y;

  /// The reading behind this point, used by the tooltip.
  final HistoryEntry entry;

  @override
  List<Object?> get props => [x, y, entry];
}
