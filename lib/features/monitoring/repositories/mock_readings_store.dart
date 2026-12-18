import 'dart:async';

import '../../../core/constants/mock_reading_constants.dart';
import '../models/pt_reading.dart';

/// Single in-memory source of truth for mock mode.
///
/// It seeds deterministic history once at construction, appends the scripted
/// live sequence on a shared timer while at least one stream is listening, and
/// notifies every listener on each append. The mock repository derives both
/// `watchLatestReadings` and `watchReadingsSince` from this store.
///
/// Note: the seeded readings include several within the last three hours, but
/// the Day filter may still look sparse right after local midnight.
class MockReadingsStore {
  MockReadingsStore({
    DateTime Function()? clock,
    this._interval = MockReadingConstants.emissionInterval,
  }) : _clock = clock ?? DateTime.now {
    _readings.addAll(_seedReadings());
  }

  final DateTime Function() _clock;
  final Duration _interval;
  final List<PtReading> _readings = [];
  final Set<StreamController<List<PtReading>>> _listeners = {};
  Timer? _timer;
  int _scriptIndex = 0;
  int _liveCounter = 0;

  /// True while the shared append timer is running.
  bool get hasActiveTimer => _timer != null;

  /// Current readings sorted ascending by timestamp, ties broken by id.
  List<PtReading> snapshot() {
    final sorted = List<PtReading>.of(_readings)..sort(_compareReading);
    return List<PtReading>.unmodifiable(sorted);
  }

  /// Emits the current snapshot immediately, then on every append.
  Stream<List<PtReading>> watchAll() {
    late final StreamController<List<PtReading>> controller;
    controller = StreamController<List<PtReading>>(
      sync: true,
      onListen: () {
        _listeners.add(controller);
        _ensureTimer();
        controller.add(snapshot());
      },
      onCancel: () {
        _listeners.remove(controller);
        if (_listeners.isEmpty) {
          _stopTimer();
        }
      },
    );
    return controller.stream;
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(_interval, (_) => _appendScriptedReading());
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _appendScriptedReading() {
    final value =
        MockReadingConstants.scriptedPtValues[_scriptIndex %
            MockReadingConstants.scriptedPtValues.length];
    _scriptIndex++;
    final id = 'mock-live-${_liveCounter.toString().padLeft(6, '0')}';
    _liveCounter++;
    _readings.add(
      PtReading(id: id, ptSeconds: value, timestamp: _clock().toUtc()),
    );
    final next = snapshot();
    for (final listener in List<StreamController<List<PtReading>>>.of(
      _listeners,
    )) {
      if (!listener.isClosed) {
        listener.add(next);
      }
    }
  }

  List<PtReading> _seedReadings() {
    final now = _clock().toUtc();
    final seeded = <PtReading>[];

    // The five newest readings keep the Phase 3 initial sequence unchanged.
    final initialCount = MockReadingConstants.initialPtValues.length;
    for (var index = 0; index < initialCount; index++) {
      final offset = initialCount - 1 - index;
      seeded.add(
        PtReading(
          id: 'mock-initial-$index',
          ptSeconds: MockReadingConstants.initialPtValues[index],
          timestamp: now.subtract(
            MockReadingConstants.initialReadingSpacing * offset,
          ),
        ),
      );
    }

    final olderCount =
        MockReadingConstants.seededHistoryReadingCount - initialCount;
    final recentCount = MockReadingConstants.seededRecentOffsetsMinutes.length;
    final totalSpan =
        Duration(days: MockReadingConstants.seededHistorySpanDays) -
        MockReadingConstants.seededOlderStart;
    for (var index = 0; index < olderCount; index++) {
      final DateTime timestamp;
      if (index < recentCount) {
        timestamp = now.subtract(
          Duration(
            minutes: MockReadingConstants.seededRecentOffsetsMinutes[index],
          ),
        );
      } else {
        final fraction = (index - recentCount) / (olderCount - recentCount - 1);
        timestamp = now
            .subtract(MockReadingConstants.seededOlderStart)
            .subtract(totalSpan * fraction);
      }
      seeded.add(
        PtReading(
          id: 'mock-seed-${index.toString().padLeft(2, '0')}',
          ptSeconds:
              MockReadingConstants.seededHistoryPtValues[index %
                  MockReadingConstants.seededHistoryPtValues.length],
          timestamp: timestamp,
        ),
      );
    }
    return seeded;
  }

  static int _compareReading(PtReading a, PtReading b) {
    final byTime = a.timestamp.compareTo(b.timestamp);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  }
}
