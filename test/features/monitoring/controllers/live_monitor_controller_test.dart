import 'package:bloc_test/bloc_test.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:coag_sense_poct/features/auth/models/patient_profile.dart';
import 'package:coag_sense_poct/features/monitoring/controllers/live_monitor_controller.dart';
import 'package:coag_sense_poct/features/monitoring/models/live_monitor_state.dart';
import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/services/baseline_delta_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/coagulation_evaluator_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/greeting_service.dart';
import 'package:coag_sense_poct/features/monitoring/services/reading_processing_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_connection_status_repository.dart';
import '../../../fakes/fake_pt_reading_repository.dart';
import '../../../fakes/test_profile.dart';
import '../../../fakes/test_readings.dart';

const AuthUser _user = testUser;
const PatientProfile _profile = testProfile;

FakePtReadingRepository manualReadings() {
  return FakePtReadingRepository(emitInitialOnListen: false);
}

LiveMonitorController buildController({
  required FakePtReadingRepository readings,
  FakeConnectionStatusRepository? connection,
  DateTime Function()? clock,
  Duration badgeInterval = const Duration(minutes: 10),
}) {
  return LiveMonitorController(
    user: _user,
    profile: _profile,
    readingRepository: readings,
    connectionRepository:
        connection ?? FakeConnectionStatusRepository(connected: false),
    processingService: const ReadingProcessingService(),
    evaluatorService: const CoagulationEvaluatorService(),
    deltaService: const BaselineDeltaService(),
    greetingService: GreetingService(clock: () => testNow),
    clock: clock ?? () => testNow,
    badgeRefreshInterval: badgeInterval,
  );
}

void main() {
  late FakePtReadingRepository readings;
  late FakeConnectionStatusRepository connection;

  setUp(() {
    readings = manualReadings();
    connection = FakeConnectionStatusRepository(connected: false);
  });

  test('starts in loading with greeting and profile baseline', () async {
    final controller = buildController(readings: readings);

    expect(controller.state.status, LiveMonitorStatus.loading);
    expect(controller.state.greeting, 'Good afternoon');
    expect(controller.state.firstName, 'Elena');
    expect(controller.state.baselinePt, 12.9);
    expect(controller.state.baselineInr, 1.1);
    expect(controller.state.takingAnticoagulants, isFalse);

    await controller.close();
  });

  blocTest<LiveMonitorController, LiveMonitorState>(
    'emits empty when there are no readings',
    build: () => buildController(readings: readings),
    act: (_) => readings.emitReadings(const []),
    expect: () => [
      isA<LiveMonitorState>()
          .having((state) => state.status, 'status', LiveMonitorStatus.empty)
          .having((state) => state.riskState, 'risk', isNull)
          .having((state) => state.chartReadings, 'chart', isEmpty),
    ],
  );

  blocTest<LiveMonitorController, LiveMonitorState>(
    'emits a loaded normal state with INR, deltas and live flag',
    build: () => buildController(readings: readings),
    act: (_) => readings.emitReadings([testReading(ptSeconds: 13.2)]),
    expect: () => [
      isA<LiveMonitorState>()
          .having((state) => state.status, 'status', LiveMonitorStatus.loaded)
          .having((state) => state.riskState, 'risk', RiskState.normal)
          .having((state) => state.latestReading?.inr, 'INR', 1.13)
          .having((state) => state.ptDelta, 'PT delta', 0.3)
          .having((state) => state.inrDelta, 'INR delta', 0.03)
          .having((state) => state.isLive, 'live', isTrue)
          .having((state) => state.latestWasInvalid, 'invalid', isFalse),
    ],
  );

  blocTest<LiveMonitorController, LiveMonitorState>(
    'a new emission updates the latest reading and chart list',
    build: () => buildController(readings: readings),
    act: (_) async {
      readings.emitReadings([
        testReading(
          id: 'a',
          ptSeconds: 12.9,
          timestamp: testNow.subtract(const Duration(minutes: 1)),
        ),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      readings.emitReadings([
        testReading(
          id: 'a',
          ptSeconds: 12.9,
          timestamp: testNow.subtract(const Duration(minutes: 1)),
        ),
        testReading(id: 'b', ptSeconds: 16.0),
      ]);
    },
    wait: const Duration(milliseconds: 5),
    expect: () => [
      isA<LiveMonitorState>().having(
        (state) => state.latestReading?.id,
        'first id',
        'a',
      ),
      isA<LiveMonitorState>()
          .having((state) => state.latestReading?.id, 'latest id', 'b')
          .having((state) => state.riskState, 'risk', RiskState.bleeding)
          .having((state) => state.chartReadings.length, 'chart length', 2),
    ],
  );

  blocTest<LiveMonitorController, LiveMonitorState>(
    'shows the notice when the latest reading is invalid',
    build: () => buildController(readings: readings),
    act: (_) => readings.emitReadings([
      testReading(
        id: 'a',
        ptSeconds: 13.2,
        timestamp: testNow.subtract(const Duration(minutes: 1)),
      ),
      testReading(id: 'b', ptSeconds: 0),
    ]),
    expect: () => [
      isA<LiveMonitorState>()
          .having((state) => state.latestWasInvalid, 'invalid', isTrue)
          .having((state) => state.latestReading?.id, 'latest id', 'a')
          .having((state) => state.chartReadings.length, 'chart length', 1),
    ],
  );

  var liveClock = testNow;
  blocTest<LiveMonitorController, LiveMonitorState>(
    'the live flag flips after ten minutes without new data',
    build: () => buildController(
      readings: readings,
      clock: () => liveClock,
      badgeInterval: const Duration(milliseconds: 5),
    ),
    act: (_) async {
      readings.emitReadings([testReading()]);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      liveClock = testNow.add(const Duration(minutes: 11));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    wait: const Duration(milliseconds: 10),
    expect: () => [
      isA<LiveMonitorState>().having((state) => state.isLive, 'live', isTrue),
      isA<LiveMonitorState>().having((state) => state.isLive, 'live', isFalse),
    ],
  );

  blocTest<LiveMonitorController, LiveMonitorState>(
    'connection changes update the pill flag',
    build: () => buildController(readings: readings, connection: connection),
    act: (_) async {
      readings.emitReadings([testReading()]);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      connection.setConnected(true);
    },
    wait: const Duration(milliseconds: 5),
    expect: () => [
      isA<LiveMonitorState>().having(
        (state) => state.isConnected,
        'initial connected',
        isFalse,
      ),
      isA<LiveMonitorState>().having(
        (state) => state.isConnected,
        'connected',
        isTrue,
      ),
    ],
  );

  blocTest<LiveMonitorController, LiveMonitorState>(
    'a stream failure keeps the last good data',
    build: () => buildController(readings: readings),
    act: (_) async {
      readings.emitReadings([testReading()]);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      readings.emitFailure();
    },
    wait: const Duration(milliseconds: 5),
    expect: () => [
      isA<LiveMonitorState>(),
      isA<LiveMonitorState>()
          .having((state) => state.status, 'status', LiveMonitorStatus.error)
          .having((state) => state.failure, 'failure', isA<ReadingsFailure>())
          .having((state) => state.latestReading, 'data kept', isNotNull)
          .having((state) => state.riskState, 'risk kept', RiskState.normal),
    ],
  );

  blocTest<LiveMonitorController, LiveMonitorState>(
    'retry resubscribes after a failure',
    build: () => buildController(readings: readings),
    act: (controller) async {
      readings.emitFailure();
      await Future<void>.delayed(const Duration(milliseconds: 5));
      controller.retry();
    },
    wait: const Duration(milliseconds: 10),
    expect: () => [
      isA<LiveMonitorState>().having(
        (state) => state.status,
        'error status',
        LiveMonitorStatus.error,
      ),
      isA<LiveMonitorState>().having(
        (state) => state.status,
        'retry status',
        LiveMonitorStatus.loading,
      ),
    ],
    verify: (_) {
      expect(readings.watchCalls, 2);
    },
  );

  test('close cancels both subscriptions', () async {
    final controller = buildController(
      readings: readings,
      connection: connection,
    );
    await pumpEventQueue();
    expect(readings.activeListeners, 1);
    expect(connection.activeListeners, 1);

    await controller.close();
    await pumpEventQueue();

    expect(readings.activeListeners, 0);
    expect(connection.activeListeners, 0);
  });
}
