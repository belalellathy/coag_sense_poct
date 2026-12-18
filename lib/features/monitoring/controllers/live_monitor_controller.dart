import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/constants/coagulation_constants.dart';
import '../../../core/error/failures.dart';
import '../../auth/models/auth_user.dart';
import '../../auth/models/patient_profile.dart';
import '../models/live_monitor_state.dart';
import '../models/pt_reading.dart';
import '../repositories/connection_status_repository.dart';
import '../repositories/pt_reading_repository.dart';
import '../services/baseline_delta_service.dart';
import '../services/coagulation_evaluator_service.dart';
import '../services/greeting_service.dart';
import '../services/reading_processing_service.dart';

/// Owns the Live Monitor screen state.
///
/// It subscribes to readings and connection streams, delegates all calculations
/// to services, and never imports Firebase.
class LiveMonitorController extends Cubit<LiveMonitorState> {
  LiveMonitorController({
    required AuthUser user,
    required PatientProfile profile,
    required this._readingRepository,
    required this._connectionRepository,
    required this._processingService,
    required this._evaluatorService,
    required this._deltaService,
    required GreetingService greetingService,
    bool isSimulatedReadings = false,
    DateTime Function()? clock,
    this._badgeRefreshInterval = CoagulationConstants.liveBadgeRefreshInterval,
  }) : _uid = user.uid,
       _clock = clock ?? DateTime.now,
       super(
         LiveMonitorState(
           status: LiveMonitorStatus.loading,
           greeting: greetingService.greeting(),
           firstName: greetingService.firstName(profile.fullName),
           baselinePt: profile.lastLabPt,
           baselineInr: profile.lastLabInr,
           takingAnticoagulants: profile.takingAnticoagulants,
           isSimulatedReadings: isSimulatedReadings,
         ),
       ) {
    _subscribe();
  }

  final String _uid;
  final PtReadingRepository _readingRepository;
  final ConnectionStatusRepository _connectionRepository;
  final ReadingProcessingService _processingService;
  final CoagulationEvaluatorService _evaluatorService;
  final BaselineDeltaService _deltaService;
  final DateTime Function() _clock;
  final Duration _badgeRefreshInterval;

  StreamSubscription<Either<Failure, List<PtReading>>>? _readingsSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  Timer? _badgeTimer;

  void _subscribe() {
    _readingsSubscription?.cancel();
    _connectionSubscription?.cancel();
    _badgeTimer?.cancel();

    _readingsSubscription = _readingRepository
        .watchLatestReadings(_uid)
        .listen(
          _onReadings,
          onError: (Object _) =>
              _onFailure(const ReadingsFailure(ReadingsFailureReason.unknown)),
        );
    _connectionSubscription = _connectionRepository.watchConnected().listen(
      _onConnection,
      onError: (Object _) => _onConnection(false),
    );
    _badgeTimer = Timer.periodic(
      _badgeRefreshInterval,
      (_) => _refreshLiveBadge(),
    );
  }

  void _onReadings(Either<Failure, List<PtReading>> result) {
    if (isClosed) {
      return;
    }
    result.match(_onFailure, _onReadingsList);
  }

  void _onReadingsList(List<PtReading> rawReadings) {
    if (isClosed) {
      return;
    }
    final processed = _processingService.process(rawReadings);

    if (processed.readings.isEmpty) {
      emit(
        state.copyWith(
          status: LiveMonitorStatus.empty,
          latestReading: null,
          chartReadings: const [],
          riskState: null,
          isLive: false,
          latestWasInvalid: processed.latestWasInvalid,
          ptDelta: null,
          inrDelta: null,
          failure: null,
        ),
      );
      return;
    }

    final latest = processed.readings.last;
    emit(
      state.copyWith(
        status: LiveMonitorStatus.loaded,
        latestReading: latest,
        chartReadings: processed.readings,
        riskState: _evaluatorService.evaluate(
          inr: latest.inr,
          takingAnticoagulants: state.takingAnticoagulants,
        ),
        isLive: _isLive(latest.timestamp),
        latestWasInvalid: processed.latestWasInvalid,
        ptDelta: _deltaService.ptDelta(
          pt: latest.ptSeconds,
          baselinePt: state.baselinePt,
        ),
        inrDelta: _deltaService.inrDelta(
          inr: latest.inr,
          baselineInr: state.baselineInr,
        ),
        failure: null,
      ),
    );
  }

  void _onFailure(Failure failure) {
    if (isClosed) {
      return;
    }
    emit(state.copyWith(status: LiveMonitorStatus.error, failure: failure));
  }

  void _onConnection(bool connected) {
    if (isClosed || state.isConnected == connected) {
      return;
    }
    emit(state.copyWith(isConnected: connected));
  }

  void _refreshLiveBadge() {
    final latest = state.latestReading;
    if (isClosed || latest == null) {
      return;
    }
    final isLive = _isLive(latest.timestamp);
    if (isLive != state.isLive) {
      emit(state.copyWith(isLive: isLive));
    }
  }

  bool _isLive(DateTime timestamp) {
    var age = _clock().difference(timestamp);
    if (age.isNegative) {
      age = Duration.zero;
    }
    return age <
        const Duration(minutes: CoagulationConstants.liveReadingMaxAgeMinutes);
  }

  /// Resubscribes after a stream failure, keeping any last good data.
  void retry() {
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        status: state.hasReadings
            ? LiveMonitorStatus.loaded
            : LiveMonitorStatus.loading,
        failure: null,
      ),
    );
    _subscribe();
  }

  @override
  Future<void> close() {
    _readingsSubscription?.cancel();
    _connectionSubscription?.cancel();
    _badgeTimer?.cancel();
    _readingsSubscription = null;
    _connectionSubscription = null;
    _badgeTimer = null;
    return super.close();
  }
}
