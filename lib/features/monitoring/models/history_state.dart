import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import 'history_chart_data.dart';
import 'history_entry.dart';
import 'history_filter.dart';
import 'history_metric.dart';
import 'insight.dart';

/// What the History screen is showing.
enum HistoryStatus { loading, empty, loaded, error }

const Object _unset = Object();

/// Everything the History screen renders.
class HistoryState extends Equatable {
  const HistoryState({
    required this.status,
    required this.selectedFilter,
    required this.selectedMetric,
    required this.entries,
    required this.visibleLogCount,
    required this.isConnected,
    required this.fullName,
    required this.baselinePt,
    required this.baselineInr,
    required this.takingAnticoagulants,
    this.chartData,
    this.insight,
    this.failure,
  });

  final HistoryStatus status;
  final HistoryFilter selectedFilter;
  final HistoryMetric selectedMetric;

  /// All entries in the window, newest first, including invalid entries.
  final List<HistoryEntry> entries;

  /// Number of measurement-log rows currently visible.
  final int visibleLogCount;

  final HistoryChartData? chartData;
  final bool isConnected;
  final String fullName;
  final double baselinePt;
  final double baselineInr;
  final bool takingAnticoagulants;
  final Insight? insight;
  final Failure? failure;

  HistoryState copyWith({
    HistoryStatus? status,
    HistoryFilter? selectedFilter,
    HistoryMetric? selectedMetric,
    List<HistoryEntry>? entries,
    int? visibleLogCount,
    Object? chartData = _unset,
    bool? isConnected,
    String? fullName,
    double? baselinePt,
    double? baselineInr,
    bool? takingAnticoagulants,
    Object? insight = _unset,
    Object? failure = _unset,
  }) {
    return HistoryState(
      status: status ?? this.status,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedMetric: selectedMetric ?? this.selectedMetric,
      entries: entries ?? this.entries,
      visibleLogCount: visibleLogCount ?? this.visibleLogCount,
      chartData: identical(chartData, _unset)
          ? this.chartData
          : chartData as HistoryChartData?,
      isConnected: isConnected ?? this.isConnected,
      fullName: fullName ?? this.fullName,
      baselinePt: baselinePt ?? this.baselinePt,
      baselineInr: baselineInr ?? this.baselineInr,
      takingAnticoagulants: takingAnticoagulants ?? this.takingAnticoagulants,
      insight: identical(insight, _unset) ? this.insight : insight as Insight?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedFilter,
    selectedMetric,
    entries,
    visibleLogCount,
    chartData,
    isConnected,
    fullName,
    baselinePt,
    baselineInr,
    takingAnticoagulants,
    insight,
    failure,
  ];
}
