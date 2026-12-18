import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/constants/history_constants.dart';
import '../../../core/constants/time_constants.dart';
import '../../../core/error/failures.dart';
import '../../auth/models/auth_user.dart';
import '../../auth/models/patient_profile.dart';
import '../models/history_entry.dart';
import '../models/history_filter.dart';
import '../models/history_metric.dart';
import '../models/history_state.dart';
import '../models/insight.dart';
import '../models/pt_reading.dart';
import '../repositories/connection_status_repository.dart';
import '../repositories/pt_reading_repository.dart';
import '../services/history_chart_service.dart';
import '../services/history_entry_service.dart';
import '../services/history_range_service.dart';
import '../services/insights_service.dart';

/// Owns the History screen state.
///
/// Data and connection subscriptions run only while the History tab is
/// active. It never imports Firebase.
class HistoryController extends Cubit<HistoryState> {
  HistoryController({
    required AuthUser user,
    required PatientProfile profile,
    required this._readingRepository,
    required this._connectionRepository,
    required this._entryService,
    required this._chartService,
    required this._rangeService,
    required this._insightsService,
    this._windowCheckInterval = TimeConstants.historyWindowCheckInterval,
  }) : _uid = user.uid,
       super(
         HistoryState(
           status: HistoryStatus.loading,
           selectedFilter: HistoryFilter.day,
           selectedMetric: HistoryMetric.inr,
           entries: const [],
           visibleLogCount: HistoryConstants.historyInitialLogCount,
           isConnected: false,
           fullName: profile.fullName,
           baselinePt: profile.lastLabPt,
           baselineInr: profile.lastLabInr,
           takingAnticoagulants: profile.takingAnticoagulants,
         ),
       );

  final String _uid;
  final PtReadingRepository _readingRepository;
  final ConnectionStatusRepository _connectionRepository;
  final HistoryEntryService _entryService;
  final HistoryChartService _chartService;
  final HistoryRangeService _rangeService;
  final InsightsService _insightsService;
  final Duration _windowCheckInterval;

  StreamSubscription<Either<Failure, List<PtReading>>>? _readingsSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  Timer? _windowTimer;
  DateTime? _lastCheckedDate;
  bool _isActive = false;
  int _emitToken = 0;

  /// True while the History tab subscriptions are running.
  bool get isActive => _isActive;

  /// Starts subscriptions for a visible History tab. Idempotent.
  void activate() {
    if (isClosed || _isActive) {
      return;
    }
    _isActive = true;
    final now = _rangeService.now();
    _lastCheckedDate = _rangeService.localDate(now);
    _subscribeConnection();
    _subscribeReadings();
    _startWindowTimer();
  }

  /// Stops subscriptions and timers; keeps the last state.
  void deactivate() {
    if (!_isActive) {
      return;
    }
    _isActive = false;
    _cancelRuntime();
  }

  void _cancelRuntime() {
    _emitToken++;
    _readingsSubscription?.cancel();
    _connectionSubscription?.cancel();
    _windowTimer?.cancel();
    _readingsSubscription = null;
    _connectionSubscription = null;
    _windowTimer = null;
  }

  void _subscribeConnection() {
    _connectionSubscription?.cancel();
    _connectionSubscription = _connectionRepository.watchConnected().listen(
      _onConnection,
      onError: (Object _) => _onConnection(false),
    );
  }

  void _subscribeReadings() {
    _readingsSubscription?.cancel();
    _readingsSubscription = null;

    final now = _rangeService.now();
    final filter = state.selectedFilter;
    _lastCheckedDate = _rangeService.localDate(now);
    final since = _rangeService.windowStart(filter, at: now);

    _readingsSubscription = _readingRepository
        .watchReadingsSince(_uid, since)
        .listen(
          _onReadings,
          onError: (Object _) =>
              _onFailure(const ReadingsFailure(ReadingsFailureReason.unknown)),
        );
  }

  void _startWindowTimer() {
    _windowTimer?.cancel();
    _windowTimer = Timer.periodic(_windowCheckInterval, (_) => _onWindowTick());
  }

  void _onConnection(bool connected) {
    if (isClosed || !_isActive || state.isConnected == connected) {
      return;
    }
    emit(state.copyWith(isConnected: connected));
  }

  void _onReadings(Either<Failure, List<PtReading>> result) {
    if (isClosed || !_isActive) {
      return;
    }
    result.match(_onFailure, _onReadingsList);
  }

  Future<void> _onReadingsList(List<PtReading> rawReadings) async {
    if (isClosed || !_isActive) {
      return;
    }
    final now = _rangeService.now();
    final filter = state.selectedFilter;
    final start = _rangeService.windowStart(filter, at: now);
    final end = _rangeService.windowEnd(at: now);
    final inWindow = rawReadings
        .where(
          (reading) => _rangeService.isInWindow(
            reading.timestamp,
            windowStart: start,
            windowEnd: end,
          ),
        )
        .toList(growable: false);
    final entries = _entryService.classify(
      inWindow,
      takingAnticoagulants: state.takingAnticoagulants,
    );
    await _publishEntries(
      entries: entries,
      now: now,
      filter: filter,
      failure: null,
    );
  }

  Future<void> _publishEntries({
    required List<HistoryEntry> entries,
    required DateTime now,
    required HistoryFilter filter,
    Failure? failure,
  }) async {
    if (isClosed) {
      return;
    }
    final token = ++_emitToken;
    final start = _rangeService.windowStart(filter, at: now);
    final end = _rangeService.windowEnd(at: now);
    final chartData = _chartService.buildChartData(
      entries: entries,
      metric: state.selectedMetric,
      filter: filter,
      windowStart: start,
      windowEnd: end,
      baselinePt: state.baselinePt,
      baselineInr: state.baselineInr,
      takingAnticoagulants: state.takingAnticoagulants,
    );

    final validEntries = entries
        .where((entry) => entry.isValid)
        .toList(growable: false);
    Insight? insight;
    final analysis = await _insightsService.analyze(
      validEntries: validEntries,
      baselinePt: state.baselinePt,
      baselineInr: state.baselineInr,
      takingAnticoagulants: state.takingAnticoagulants,
    );
    analysis.match((_) => insight = null, (value) => insight = value);

    if (isClosed || !_isActive || token != _emitToken) {
      return;
    }
    final status = failure != null
        ? HistoryStatus.error
        : entries.isEmpty
        ? HistoryStatus.empty
        : HistoryStatus.loaded;
    emit(
      state.copyWith(
        status: status,
        entries: entries,
        chartData: chartData,
        insight: insight,
        failure: failure,
      ),
    );
  }

  void _onFailure(Failure failure) {
    if (isClosed || !_isActive) {
      return;
    }
    _emitToken++;
    emit(state.copyWith(status: HistoryStatus.error, failure: failure));
  }

  void _onWindowTick() {
    if (isClosed || !_isActive) {
      return;
    }
    final now = _rangeService.now();
    final last = _lastCheckedDate;
    if (last == null || _rangeService.hasLocalDateChanged(last, current: now)) {
      if (last != null && state.selectedFilter == HistoryFilter.day) {
        _emitToken++;
        emit(
          state.copyWith(
            status: HistoryStatus.loading,
            entries: const [],
            chartData: null,
            insight: null,
            failure: null,
            visibleLogCount: HistoryConstants.historyInitialLogCount,
          ),
        );
      }
      _subscribeReadings();
      return;
    }

    final start = _rangeService.windowStart(state.selectedFilter, at: now);
    final end = _rangeService.windowEnd(at: now);
    final kept = state.entries
        .where(
          (entry) => _rangeService.isInWindow(
            entry.timestamp,
            windowStart: start,
            windowEnd: end,
          ),
        )
        .toList(growable: false);
    if (kept.length == state.entries.length) {
      return;
    }
    _publishEntries(
      entries: kept,
      now: now,
      filter: state.selectedFilter,
      failure: state.failure,
    );
  }

  /// Switches the time window. Cancels the old readings stream first.
  void selectFilter(HistoryFilter filter) {
    if (isClosed || filter == state.selectedFilter) {
      return;
    }
    _readingsSubscription?.cancel();
    _readingsSubscription = null;
    _emitToken++;
    emit(
      state.copyWith(
        selectedFilter: filter,
        status: HistoryStatus.loading,
        entries: const [],
        visibleLogCount: HistoryConstants.historyInitialLogCount,
        chartData: null,
        insight: null,
        failure: null,
      ),
    );
    if (_isActive) {
      _subscribeReadings();
    }
  }

  /// Switches the chart metric without resubscribing.
  void selectMetric(HistoryMetric metric) {
    if (isClosed || metric == state.selectedMetric) {
      return;
    }
    final now = _rangeService.now();
    final filter = state.selectedFilter;
    final start = _rangeService.windowStart(filter, at: now);
    final end = _rangeService.windowEnd(at: now);
    final chartData = _chartService.buildChartData(
      entries: state.entries,
      metric: metric,
      filter: filter,
      windowStart: start,
      windowEnd: end,
      baselinePt: state.baselinePt,
      baselineInr: state.baselineInr,
      takingAnticoagulants: state.takingAnticoagulants,
    );
    emit(state.copyWith(selectedMetric: metric, chartData: chartData));
  }

  /// Reveals the next page of measurement-log rows.
  void showMoreLogs() {
    if (isClosed) {
      return;
    }
    final total = state.entries.length;
    final next = math.min(
      state.visibleLogCount + HistoryConstants.historyLogPageSize,
      total,
    );
    if (next <= state.visibleLogCount) {
      return;
    }
    emit(state.copyWith(visibleLogCount: next));
  }

  /// Resubscribes after a stream failure, keeping any last good data.
  void retry() {
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        status: state.entries.isEmpty
            ? HistoryStatus.loading
            : HistoryStatus.loaded,
        failure: null,
      ),
    );
    if (_isActive) {
      _subscribeReadings();
    }
  }

  @override
  Future<void> close() {
    _isActive = false;
    _cancelRuntime();
    return super.close();
  }
}
