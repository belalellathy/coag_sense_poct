import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import 'coagulation_reading.dart';
import 'risk_state.dart';

/// What the Live Monitor screen is showing.
enum LiveMonitorStatus { loading, empty, loaded, error }

const Object _unset = Object();

/// Everything the Live Monitor screen renders.
///
/// The controller owns all calculations: the view only formats these values.
class LiveMonitorState extends Equatable {
  const LiveMonitorState({
    required this.status,
    required this.greeting,
    required this.firstName,
    required this.baselinePt,
    required this.baselineInr,
    required this.takingAnticoagulants,
    required this.isSimulatedReadings,
    this.latestReading,
    this.chartReadings = const [],
    this.riskState,
    this.isLive = false,
    this.isConnected = false,
    this.latestWasInvalid = false,
    this.ptDelta,
    this.inrDelta,
    this.failure,
  });

  final LiveMonitorStatus status;

  /// `Good morning`, `Good afternoon` or `Good evening`.
  final String greeting;

  /// The first whitespace-separated token of the profile name.
  final String firstName;

  final double baselinePt;
  final double baselineInr;
  final bool takingAnticoagulants;

  /// Whether the mock readings repository is active (debug only).
  final bool isSimulatedReadings;

  /// The latest valid reading, or null when there are none.
  final CoagulationReading? latestReading;

  /// Up to five valid readings, ascending by time, for the chart.
  final List<CoagulationReading> chartReadings;

  /// The real risk state, from the latest valid reading. Null when empty.
  final RiskState? riskState;

  /// True while the latest reading is younger than the live threshold.
  final bool isLive;

  final bool isConnected;

  /// True when the newest reading was dropped as invalid.
  final bool latestWasInvalid;

  final double? ptDelta;
  final double? inrDelta;

  /// The last stream failure, kept while previous data stays visible.
  final Failure? failure;

  bool get hasReadings => latestReading != null;

  LiveMonitorState copyWith({
    LiveMonitorStatus? status,
    String? greeting,
    String? firstName,
    double? baselinePt,
    double? baselineInr,
    bool? takingAnticoagulants,
    bool? isSimulatedReadings,
    Object? latestReading = _unset,
    List<CoagulationReading>? chartReadings,
    Object? riskState = _unset,
    bool? isLive,
    bool? isConnected,
    bool? latestWasInvalid,
    Object? ptDelta = _unset,
    Object? inrDelta = _unset,
    Object? failure = _unset,
  }) {
    return LiveMonitorState(
      status: status ?? this.status,
      greeting: greeting ?? this.greeting,
      firstName: firstName ?? this.firstName,
      baselinePt: baselinePt ?? this.baselinePt,
      baselineInr: baselineInr ?? this.baselineInr,
      takingAnticoagulants: takingAnticoagulants ?? this.takingAnticoagulants,
      isSimulatedReadings: isSimulatedReadings ?? this.isSimulatedReadings,
      latestReading: identical(latestReading, _unset)
          ? this.latestReading
          : latestReading as CoagulationReading?,
      chartReadings: chartReadings ?? this.chartReadings,
      riskState: identical(riskState, _unset)
          ? this.riskState
          : riskState as RiskState?,
      isLive: isLive ?? this.isLive,
      isConnected: isConnected ?? this.isConnected,
      latestWasInvalid: latestWasInvalid ?? this.latestWasInvalid,
      ptDelta: identical(ptDelta, _unset) ? this.ptDelta : ptDelta as double?,
      inrDelta: identical(inrDelta, _unset)
          ? this.inrDelta
          : inrDelta as double?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    greeting,
    firstName,
    baselinePt,
    baselineInr,
    takingAnticoagulants,
    isSimulatedReadings,
    latestReading,
    chartReadings,
    riskState,
    isLive,
    isConnected,
    latestWasInvalid,
    ptDelta,
    inrDelta,
    failure,
  ];
}
