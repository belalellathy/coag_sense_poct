import 'dart:math' as math;

import '../../../core/constants/chart_constants.dart';
import '../../../core/constants/coagulation_constants.dart';
import '../../../core/utils/reading_formatter.dart';
import '../models/chart_point.dart';
import '../models/history_chart_data.dart';
import '../models/history_entry.dart';
import '../models/history_filter.dart';
import '../models/history_metric.dart';

/// Builds History chart data for the selected metric.
///
/// Invalid entries are excluded from plotting. Y-domains are independent per
/// metric and cover the data, the baseline, and (for INR only) the Normal
/// band. Pure Dart.
class HistoryChartService {
  const HistoryChartService({this.formatter = const ReadingFormatter()});

  final ReadingFormatter formatter;

  HistoryChartData buildChartData({
    required List<HistoryEntry> entries,
    required HistoryMetric metric,
    required HistoryFilter filter,
    required DateTime windowStart,
    required DateTime windowEnd,
    required double baselinePt,
    required double baselineInr,
    required bool takingAnticoagulants,
  }) {
    final valid = entries.where((entry) => entry.isValid).toList()
      ..sort((a, b) {
        final byTime = a.timestamp.compareTo(b.timestamp);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });

    final points = <ChartPoint>[];
    for (final entry in valid) {
      final double? y = metric == HistoryMetric.inr
          ? entry.inr
          : entry.ptSeconds;
      if (y == null) {
        continue;
      }
      points.add(
        ChartPoint(
          x: entry.timestamp.millisecondsSinceEpoch.toDouble(),
          y: y,
          entry: entry,
        ),
      );
    }

    final xMin = windowStart.toUtc().millisecondsSinceEpoch.toDouble();
    final latestX = points.isEmpty ? xMin : points.last.x;
    var xMax = windowEnd.toUtc().millisecondsSinceEpoch.toDouble();
    if (latestX > xMax) {
      xMax = latestX;
    }
    if (xMax < xMin) {
      xMax = xMin;
    }

    final baseline = metric == HistoryMetric.inr ? baselineInr : baselinePt;
    final double? bandMin;
    final double? bandMax;
    if (metric == HistoryMetric.inr) {
      bandMin = takingAnticoagulants
          ? CoagulationConstants.anticoagulatedInrMinimum
          : CoagulationConstants.normalInrMinimum;
      bandMax = takingAnticoagulants
          ? CoagulationConstants.anticoagulatedInrMaximum
          : CoagulationConstants.normalInrMaximum;
    } else {
      bandMin = null;
      bandMax = null;
    }

    final values = <double>[
      for (final point in points) point.y,
      baseline,
      ?bandMin,
      ?bandMax,
    ];
    var dataMin = values.reduce(math.min);
    var dataMax = values.reduce(math.max);

    final minimumSpan = metric == HistoryMetric.inr
        ? ChartConstants.minimumInrSpan
        : ChartConstants.minimumPtSpan;
    var span = dataMax - dataMin;
    if (span < minimumSpan) {
      span = minimumSpan;
    }
    final minimumPadding = metric == HistoryMetric.inr
        ? ChartConstants.minimumRangePadding
        : ChartConstants.minimumPtRangePadding;
    final padding = math.max(
      span * ChartConstants.yAxisPaddingFraction,
      minimumPadding,
    );
    var yMin = dataMin - padding;
    var yMax = dataMax + padding;
    if (yMin < 0) {
      yMin = 0;
    }
    if (yMax <= yMin) {
      yMax = yMin + minimumSpan;
    }
    dataMin = yMin;
    dataMax = yMax;

    return HistoryChartData(
      points: List<ChartPoint>.unmodifiable(points),
      xMin: xMin,
      xMax: xMax,
      yMin: yMin,
      yMax: yMax,
      yTicks: List<double>.unmodifiable(_yTicks(yMin, yMax)),
      xTicks: List<ChartAxisTick>.unmodifiable(_xTicks(xMin, xMax, filter)),
      baseline: baseline,
      normalBandMin: bandMin,
      normalBandMax: bandMax,
    );
  }

  List<double> _yTicks(double yMin, double yMax) {
    final range = yMax - yMin;
    if (range <= 0 || !range.isFinite) {
      return [_roundTick(yMin)];
    }
    final rawStep = range / (ChartConstants.yAxisTickCount - 1).toDouble();
    final step = _niceStep(rawStep);
    final first = (yMin / step).ceil() * step;
    final ticks = <double>[];
    final maxIterations = ChartConstants.yAxisTickCount * 2;
    for (var i = 0; i < maxIterations; i++) {
      final value = _roundTick(first + step * i);
      if (value > yMax + ChartConstants.axisIndexTolerance) {
        break;
      }
      if (value >= yMin - ChartConstants.axisIndexTolerance) {
        ticks.add(value);
      }
    }
    if (ticks.isEmpty) {
      ticks.add(_roundTick(yMin));
    }
    return ticks;
  }

  double _niceStep(double rawStep) {
    if (rawStep <= 0 || !rawStep.isFinite) {
      return 1;
    }
    final exponent = (math.log(rawStep) / math.ln10).floor();
    final magnitude = math.pow(10, exponent).toDouble();
    final fraction = rawStep / magnitude;
    var niceFraction = ChartConstants.niceStepFractions.last;
    for (final candidate in ChartConstants.niceStepFractions) {
      if (fraction <= candidate) {
        niceFraction = candidate;
        break;
      }
    }
    return niceFraction * magnitude;
  }

  double _roundTick(double value) {
    final factor = math.pow(10, ChartConstants.tickRoundingDecimalPlaces);
    return (value * factor).roundToDouble() / factor;
  }

  List<ChartAxisTick> _xTicks(double xMin, double xMax, HistoryFilter filter) {
    final span = xMax - xMin;
    if (span <= 0) {
      return [_tickFor(xMin, filter)];
    }
    final count = ChartConstants.xAxisTickCount;
    final ticks = <ChartAxisTick>[];
    for (var i = 0; i < count; i++) {
      final fraction = count == 1 ? 0.0 : i / (count - 1);
      ticks.add(_tickFor(xMin + span * fraction, filter));
    }
    return ticks;
  }

  ChartAxisTick _tickFor(double x, HistoryFilter filter) {
    final timestamp = DateTime.fromMillisecondsSinceEpoch(
      x.round(),
      isUtc: true,
    );
    final label = switch (filter) {
      HistoryFilter.day => formatter.formatDayAxisLabel(timestamp),
      HistoryFilter.week => formatter.formatWeekAxisLabel(timestamp),
      HistoryFilter.month => formatter.formatMonthAxisLabel(timestamp),
    };
    return ChartAxisTick(value: x, label: label);
  }
}
