import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/utils/reading_formatter.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/test_profile.dart';
import '../fakes/test_readings.dart';
import '../helpers/auth_test_harness.dart';

Future<AuthTestHarness> pumpLiveMonitor(
  WidgetTester tester, {
  List<PtReading>? readings,
  bool connected = true,
  bool isSimulated = false,
  Size size = const Size(390, 844),
}) {
  return pumpAuthApp(
    tester,
    initialUser: testUser,
    profile: testProfile,
    readings: readings ?? testNormalReadings(),
    connected: connected,
    isSimulatedReadings: isSimulated,
    size: size,
  );
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final formatter = const ReadingFormatter();

  testWidgets('renders the normal state with the exact copy', (tester) async {
    await pumpLiveMonitor(tester);
    await tester.pumpAndSettle();

    expect(find.text('${AppStrings.greetingAfternoon},'), findsOneWidget);
    expect(find.text('Elena'), findsOneWidget);
    expect(
      find.text(
        '${AppStrings.lastUpdatedPrefix}'
        '${formatter.formatTimestamp(testNow)}',
      ),
      findsOneWidget,
    );
    expect(find.text(AppStrings.connectionSynced), findsOneWidget);
    expect(find.text(AppStrings.sensorBannerCopy), findsOneWidget);

    expect(find.text(AppStrings.ptLabel), findsOneWidget);
    expect(find.text('12.8'), findsOneWidget);
    expect(find.text(AppStrings.secondsUnit), findsOneWidget);
    expect(find.text(AppStrings.ptCaption), findsOneWidget);
    expect(
      find.text(formatter.formatPtDelta(-0.1, testProfile.lastLabPt)),
      findsOneWidget,
    );

    expect(find.text(AppStrings.inrLabel), findsOneWidget);
    expect(find.text('1.09'), findsWidgets);
    expect(find.text(AppStrings.inrCaption), findsOneWidget);
    expect(
      find.text(formatter.formatInrDelta(-0.01, testProfile.lastLabInr)),
      findsOneWidget,
    );

    expect(find.text(AppStrings.liveBadgeLabel), findsOneWidget);
    expect(find.text(AppStrings.statusNormal), findsOneWidget);
    expect(find.text(AppStrings.statusCardNormalTitle), findsOneWidget);
    expect(find.text(AppStrings.baselineAlignmentCopy), findsOneWidget);
    expect(find.text('Preview Risk States:'), findsNothing);

    expect(find.text(AppStrings.recentReadingsTitle), findsOneWidget);
    expect(find.text(AppStrings.recentReadingsSubtitle), findsOneWidget);
    expect(find.text(AppStrings.historyLinkLabel), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the clotting state', (tester) async {
    await pumpLiveMonitor(tester, readings: [testReading(ptSeconds: 8.0)]);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.statusCardClottingTitle), findsOneWidget);
    expect(find.text(AppStrings.clottingStatusCopy), findsOneWidget);
    expect(find.text(AppStrings.statusClottingRisk), findsOneWidget);
  });

  testWidgets('renders the bleeding state', (tester) async {
    await pumpLiveMonitor(tester, readings: [testReading(ptSeconds: 16.0)]);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.statusCardBleedingTitle), findsOneWidget);
    expect(find.text(AppStrings.bleedingStatusCopy), findsOneWidget);
    expect(find.text(AppStrings.statusBleedingRisk), findsOneWidget);
  });

  testWidgets('status card has no risk-state override controls', (
    tester,
  ) async {
    await pumpLiveMonitor(tester);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.statusCardNormalTitle), findsOneWidget);
    expect(find.text(AppStrings.statusNormal), findsOneWidget);
    expect(find.text('Clotting'), findsNothing);
    expect(find.text('Bleeding'), findsNothing);
  });

  testWidgets('History link opens History', (tester) async {
    await pumpLiveMonitor(tester);
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text(AppStrings.historyLinkLabel));
    expect(find.text(AppStrings.historyTitle), findsNWidgets(2));
  });

  testWidgets('renders the empty state without badges, deltas or chart', (
    tester,
  ) async {
    await pumpLiveMonitor(tester, readings: const []);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.emptyValue), findsNWidgets(2));
    expect(find.text(AppStrings.liveBadgeLabel), findsNothing);
    expect(find.text(AppStrings.lastReadingBadgeLabel), findsNothing);
    expect(find.text(AppStrings.noReadingsYet), findsNWidgets(2));
    expect(
      find.text('${AppStrings.lastUpdatedPrefix}${AppStrings.noReadingsYet}'),
      findsOneWidget,
    );
    expect(find.byType(LineChart), findsNothing);
    expect(find.text('Preview Risk States:'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the mock subtitle shows when simulated readings are active', (
    tester,
  ) async {
    await pumpLiveMonitor(tester, isSimulated: true);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.recentReadingsMockSubtitle), findsOneWidget);
    expect(find.text(AppStrings.recentReadingsSubtitle), findsNothing);
  });

  testWidgets('offline shows the offline pill', (tester) async {
    await pumpLiveMonitor(tester, connected: false);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.connectionOffline), findsOneWidget);
    expect(find.text(AppStrings.connectionSynced), findsNothing);
  });

  testWidgets('an invalid latest reading shows the notice and drops it', (
    tester,
  ) async {
    await pumpLiveMonitor(
      tester,
      readings: [
        testReading(
          id: 'valid',
          ptSeconds: 13.2,
          timestamp: testNow.subtract(const Duration(minutes: 1)),
        ),
        testReading(id: 'invalid', ptSeconds: 0),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.invalidReadingNotice), findsOneWidget);
    expect(find.text('13.2'), findsOneWidget);
    expect(find.text(AppStrings.statusCardNormalTitle), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('a stream error keeps the data and Retry resubscribes', (
    tester,
  ) async {
    final harness = await pumpLiveMonitor(tester);
    await tester.pumpAndSettle();

    harness.readingRepository.emitFailure();
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.readingsLoadFailed), findsOneWidget);
    expect(find.text(AppStrings.retryAction), findsOneWidget);
    expect(find.text('12.8'), findsOneWidget);
    expect(find.text(AppStrings.statusCardNormalTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.retryAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.readingsLoadFailed), findsNothing);
    expect(find.text(AppStrings.statusCardNormalTitle), findsOneWidget);
  });

  for (final size in <Size>[
    const Size(320, 568),
    const Size(390, 844),
    const Size(834, 1112),
  ]) {
    testWidgets('lays out without overflow at ${size.width}x${size.height}', (
      tester,
    ) async {
      await pumpLiveMonitor(tester, size: size);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.sensorBannerCopy), findsOneWidget);
      expect(find.text(AppStrings.recentReadingsTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
