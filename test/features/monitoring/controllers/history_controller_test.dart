import 'package:bloc_test/bloc_test.dart';
import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/monitoring/controllers/history_controller.dart';
import 'package:coag_sense_poct/features/monitoring/models/history_entry.dart';
import 'package:coag_sense_poct/features/monitoring/models/history_filter.dart';
import 'package:coag_sense_poct/features/monitoring/models/history_metric.dart';
import 'package:coag_sense_poct/features/monitoring/models/history_state.dart';
import 'package:coag_sense_poct/features/monitoring/models/insight.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_chart_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_entry_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_range_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/insights_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../fakes/fake_connection_status_repository.dart';
import '../../../fakes/fake_pt_reading_repository.dart';
import '../../../fakes/test_profile.dart';
import '../../../fakes/test_readings.dart';

class FakeInsightsService implements InsightsService {
  FakeInsightsService({this.result = const Right(null)});

  Either<Failure, Insight?> result;
  int callCount = 0;
  List<HistoryEntry> lastEntries = const [];

  @override
  Future<Either<Failure, Insight?>> analyze({
    required List<HistoryEntry> validEntries,
    required double baselinePt,
    required double baselineInr,
    required bool takingAnticoagulants,
  }) async {
    callCount++;
    lastEntries = validEntries;
    return result;
  }
}

class MutableClock {
  MutableClock(this.now);

  DateTime now;

  DateTime call() => now;
}

class ControllerHarness {
  ControllerHarness({
    required this.controller,
    required this.readings,
    required this.connection,
    required this.insights,
    required this.clock,
  });

  final HistoryController controller;
  final FakePtReadingRepository readings;
  final FakeConnectionStatusRepository connection;
  final FakeInsightsService insights;
  final MutableClock clock;
}

ControllerHarness buildHarness({
  Duration windowCheckInterval = const Duration(minutes: 10),
  FakeInsightsService? insights,
  FakePtReadingRepository? readings,
}) {
  final clock = MutableClock(testNow);
  final readingRepo =
      readings ?? FakePtReadingRepository(emitInitialOnListen: false);
  final connection = FakeConnectionStatusRepository(connected: false);
  final insightsService = insights ?? FakeInsightsService();
  final controller = HistoryController(
    user: testUser,
    profile: testProfile,
    readingRepository: readingRepo,
    connectionRepository: connection,
    entryService: const HistoryEntryService(),
    chartService: const HistoryChartService(),
    rangeService: HistoryRangeService(clock: clock.call),
    insightsService: insightsService,
    windowCheckInterval: windowCheckInterval,
  );
  return ControllerHarness(
    controller: controller,
    readings: readingRepo,
    connection: connection,
    insights: insightsService,
    clock: clock,
  );
}

Future<void> settle() async {
  await Future<void>.delayed(const Duration(milliseconds: 10));
}

void main() {
  late ControllerHarness harness;

  blocTest<HistoryController, HistoryState>(
    'emits loaded with chart data, then the connection change',
    build: () {
      harness = buildHarness();
      return harness.controller..activate();
    },
    act: (_) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      harness.readings.emitReadings([testReading(id: 'a', ptSeconds: 13.2)]);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      harness.connection.setConnected(true);
    },
    wait: const Duration(milliseconds: 30),
    expect: () => [
      isA<HistoryState>()
          .having((state) => state.status, 'status', HistoryStatus.loaded)
          .having((state) => state.entries.length, 'entries', 1)
          .having((state) => state.chartData!.points.length, 'points', 1),
      isA<HistoryState>().having(
        (state) => state.isConnected,
        'connected',
        isTrue,
      ),
    ],
  );

  test('emits loaded state with entries, chart data and insight', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    harness.readings.emitReadings([
      testReading(
        id: 'a',
        ptSeconds: 13.2,
        timestamp: testNow.subtract(const Duration(minutes: 1)),
      ),
    ]);
    await settle();

    final state = harness.controller.state;
    expect(state.status, HistoryStatus.loaded);
    expect(state.entries, hasLength(1));
    expect(state.chartData!.points, hasLength(1));
    expect(state.failure, isNull);
    expect(harness.insights.callCount, 1);

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test('activate is idempotent and deactivate cancels subscriptions', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    expect(harness.controller.isActive, isTrue);
    expect(harness.readings.sinceWatchCalls, 1);
    expect(harness.readings.activeSinceListeners, 1);
    expect(harness.connection.activeListeners, 1);

    harness.controller.activate();
    await settle();
    expect(harness.readings.sinceWatchCalls, 1);

    harness.controller.deactivate();
    await settle();
    expect(harness.controller.isActive, isFalse);
    expect(harness.readings.activeSinceListeners, 0);
    expect(harness.connection.activeListeners, 0);

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test('deactivate keeps last state and re-activate resubscribes', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    harness.readings.emitReadings([testReading(id: 'a', ptSeconds: 13.2)]);
    await settle();
    expect(harness.controller.state.entries, hasLength(1));

    harness.controller.deactivate();
    await settle();
    expect(harness.controller.state.entries, hasLength(1));
    expect(harness.readings.activeSinceListeners, 0);

    harness.controller.activate();
    await settle();
    expect(harness.readings.sinceWatchCalls, 2);
    expect(harness.readings.activeSinceListeners, 1);
    expect(harness.controller.state.entries, hasLength(1));

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test(
    'switching filters cancels before subscribing; at most one active',
    () async {
      final harness = buildHarness();
      harness.controller.activate();
      await settle();

      harness.controller.selectFilter(HistoryFilter.week);
      await settle();
      harness.controller.selectFilter(HistoryFilter.month);
      await settle();

      expect(harness.controller.state.selectedFilter, HistoryFilter.month);
      expect(harness.controller.state.visibleLogCount, 10);
      expect(harness.readings.sinceWatchCalls, 3);
      expect(harness.readings.maxActiveSinceListeners, 1);
      expect(harness.readings.activeSinceListeners, 1);

      // Selecting the already selected filter is a no-op.
      harness.controller.selectFilter(HistoryFilter.month);
      await settle();
      expect(harness.readings.sinceWatchCalls, 3);

      await harness.controller.close();
      await harness.readings.close();
      await harness.connection.close();
    },
  );

  test('metric switch rebuilds chart data without resubscribing', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    harness.readings.emitReadings([testReading(id: 'a', ptSeconds: 13.2)]);
    await settle();
    expect(harness.readings.sinceWatchCalls, 1);

    harness.controller.selectMetric(HistoryMetric.pt);
    await settle();

    final state = harness.controller.state;
    expect(state.selectedMetric, HistoryMetric.pt);
    expect(harness.readings.sinceWatchCalls, 1);
    expect(state.chartData!.points.single.y, state.entries.single.ptSeconds);

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test('empty range yields empty while filter stays usable', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    harness.readings.emitReadings(const []);
    await settle();

    expect(harness.controller.state.status, HistoryStatus.empty);
    expect(harness.controller.state.chartData!.points, isEmpty);

    harness.controller.selectFilter(HistoryFilter.week);
    await settle();
    expect(harness.controller.state.selectedFilter, HistoryFilter.week);

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test(
    'invalid entries stay in logs and count but not in chart points',
    () async {
      final harness = buildHarness();
      harness.controller.activate();
      await settle();
      harness.readings.emitReadings([
        testReading(
          id: 'valid',
          ptSeconds: 13.2,
          timestamp: testNow.subtract(const Duration(minutes: 1)),
        ),
        testReading(id: 'invalid', ptSeconds: 0),
      ]);
      await settle();

      final state = harness.controller.state;
      expect(state.status, HistoryStatus.loaded);
      expect(state.entries, hasLength(2));
      expect(state.entries.where((entry) => !entry.isValid), hasLength(1));
      expect(state.chartData!.points, hasLength(1));
      expect(state.chartData!.points.single.entry.id, 'valid');
      expect(AppStrings.historyEntriesCount(state.entries.length), '2 entries');
      expect(AppStrings.historyEntriesCount(1), '1 entry');

      await harness.controller.close();
      await harness.readings.close();
      await harness.connection.close();
    },
  );

  test('showMoreLogs reveals 10 rows at a time capped at the total', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    final readings = <PtReading>[
      for (var i = 0; i < 25; i++)
        testReading(
          id: 'r-$i',
          ptSeconds: 13.0,
          timestamp: testNow.subtract(Duration(minutes: i)),
        ),
    ];
    harness.readings.emitReadings(readings);
    await settle();
    expect(harness.controller.state.visibleLogCount, 10);
    expect(harness.controller.state.entries, hasLength(25));

    harness.controller.showMoreLogs();
    expect(harness.controller.state.visibleLogCount, 20);
    harness.controller.showMoreLogs();
    expect(harness.controller.state.visibleLogCount, 25);
    harness.controller.showMoreLogs();
    expect(harness.controller.state.visibleLogCount, 25);
    final ids = harness.controller.state.entries
        .take(harness.controller.state.visibleLogCount)
        .map((entry) => entry.id)
        .toList();
    expect(ids.toSet(), hasLength(25));

    // Visible count is preserved when a new reading arrives.
    harness.readings.emitReadings([
      ...readings,
      testReading(id: 'new', ptSeconds: 13.0, timestamp: testNow),
    ]);
    await settle();
    expect(harness.controller.state.visibleLogCount, 25);
    expect(harness.controller.state.entries, hasLength(26));

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test(
    'rolling-window upkeep drops expired readings without resubscribing',
    () async {
      final harness = buildHarness(
        windowCheckInterval: const Duration(milliseconds: 5),
      );
      harness.controller.activate();
      await settle();
      harness.controller.selectFilter(HistoryFilter.week);
      await settle();

      final nearStart = testNow
          .toUtc()
          .subtract(const Duration(days: 7))
          .add(const Duration(hours: 1));
      harness.readings.emitReadings([
        testReading(id: 'old', ptSeconds: 13.0, timestamp: nearStart),
        testReading(id: 'new', ptSeconds: 13.0, timestamp: testNow),
      ]);
      await settle();
      expect(harness.controller.state.entries, hasLength(2));
      expect(harness.readings.sinceWatchCalls, 2);

      // Move forward two hours on the same local date so the week rolls.
      harness.clock.now = testNow.add(const Duration(hours: 2));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(harness.controller.state.entries.map((entry) => entry.id), [
        'new',
      ]);
      expect(harness.readings.sinceWatchCalls, 2);

      await harness.controller.close();
      await harness.readings.close();
      await harness.connection.close();
    },
  );

  test('local date rollover resubscribes with the new since', () async {
    final harness = buildHarness(
      windowCheckInterval: const Duration(milliseconds: 5),
    );
    harness.controller.activate();
    await settle();
    expect(harness.readings.sinceRequests.single, DateTime(2026, 12, 7));

    harness.clock.now = DateTime(2026, 12, 8, 0, 0, 1);
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(harness.readings.sinceWatchCalls, 2);
    expect(harness.readings.sinceRequests.last, DateTime(2026, 12, 8));
    expect(harness.readings.maxActiveSinceListeners, 1);

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test('stream failure keeps last good data and retry resubscribes', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    harness.readings.emitReadings([testReading(id: 'a', ptSeconds: 13.2)]);
    await settle();
    expect(harness.controller.state.status, HistoryStatus.loaded);

    harness.readings.emitFailure();
    await settle();
    expect(harness.controller.state.status, HistoryStatus.error);
    expect(harness.controller.state.failure, isA<ReadingsFailure>());
    expect(harness.controller.state.entries, hasLength(1));
    expect(harness.controller.state.chartData!.points, hasLength(1));

    harness.controller.retry();
    await settle();
    expect(harness.controller.state.failure, isNull);
    expect(harness.controller.state.status, HistoryStatus.loaded);
    expect(harness.readings.sinceWatchCalls, 2);
    expect(harness.readings.activeSinceListeners, 1);

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test('connection pill follows the connection stream', () async {
    final harness = buildHarness();
    harness.controller.activate();
    await settle();
    expect(harness.controller.state.isConnected, isFalse);

    harness.connection.setConnected(true);
    await settle();
    expect(harness.controller.state.isConnected, isTrue);

    harness.connection.setConnected(false);
    await settle();
    expect(harness.controller.state.isConnected, isFalse);

    await harness.controller.close();
    await harness.readings.close();
    await harness.connection.close();
  });

  test(
    'insights service is called and null insight keeps the slot empty',
    () async {
      final insights = FakeInsightsService();
      final harness = buildHarness(insights: insights);
      harness.controller.activate();
      await settle();
      harness.readings.emitReadings([
        testReading(
          id: 'valid',
          ptSeconds: 13.2,
          timestamp: testNow.subtract(const Duration(minutes: 1)),
        ),
        testReading(id: 'invalid', ptSeconds: 0),
      ]);
      await settle();

      expect(insights.callCount, 1);
      expect(insights.lastEntries, hasLength(1));
      expect(harness.controller.state.insight, isNull);

      insights.result = const Right(
        Insight(summary: 'Stable', riskState: RiskState.normal),
      );
      harness.readings.emitReadings([
        testReading(id: 'valid', ptSeconds: 13.2),
      ]);
      await settle();
      expect(harness.controller.state.insight?.summary, 'Stable');

      await harness.controller.close();
      await harness.readings.close();
      await harness.connection.close();
    },
  );

  test('close cancels subscriptions and timers', () async {
    final harness = buildHarness(
      windowCheckInterval: const Duration(milliseconds: 5),
    );
    harness.controller.activate();
    await settle();
    expect(harness.readings.activeSinceListeners, 1);
    expect(harness.connection.activeListeners, 1);

    await harness.controller.close();
    await settle();
    expect(harness.readings.activeSinceListeners, 0);
    expect(harness.connection.activeListeners, 0);

    harness.clock.now = DateTime(2026, 12, 8, 0, 1);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(harness.readings.sinceWatchCalls, 1);

    await harness.readings.close();
    await harness.connection.close();
  });
}
