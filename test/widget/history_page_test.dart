import 'package:coag_sense_poct/core/constants/app_dimensions.dart';
import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:coag_sense_poct/features/monitoring/views/widgets/history_header.dart';
import 'package:coag_sense_poct/features/monitoring/views/widgets/measurement_logs_section.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/test_profile.dart';
import '../fakes/test_readings.dart';
import '../helpers/auth_test_harness.dart';

List<PtReading> historyReadings() {
  return [
    testReading(
      id: 'normal',
      ptSeconds: 13.2,
      timestamp: DateTime(2026, 12, 7, 16, 15),
    ),
    testReading(
      id: 'clotting',
      ptSeconds: 8.0,
      timestamp: DateTime(2026, 12, 7, 15, 15),
    ),
    testReading(
      id: 'bleeding',
      ptSeconds: 16.0,
      timestamp: DateTime(2026, 12, 7, 14, 15),
    ),
    testReading(
      id: 'invalid',
      ptSeconds: 0,
      timestamp: DateTime(2026, 12, 7, 13, 15),
    ),
  ];
}

List<PtReading> manyReadings(int count) {
  return [
    for (var i = 0; i < count; i++)
      testReading(
        id: 'h-$i',
        ptSeconds: 13.0,
        timestamp: testNow.subtract(Duration(minutes: i)),
      ),
  ];
}

Future<AuthTestHarness> pumpHistory(
  WidgetTester tester, {
  List<PtReading>? readings,
  bool connected = true,
  Size size = const Size(390, 844),
}) async {
  final harness = await pumpAuthApp(
    tester,
    initialUser: testUser,
    profile: testProfile,
    readings: readings ?? historyReadings(),
    connected: connected,
    size: size,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.historyTabLabel));
  await tester.pumpAndSettle();
  return harness;
}

void main() {
  testWidgets('renders header, controls, chart labels and all log badges', (
    tester,
  ) async {
    await pumpHistory(tester);

    final header = find.byType(HistoryHeader);
    expect(
      find.descendant(of: header, matching: find.text(AppStrings.historyTitle)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: header,
        matching: find.text('Elena Rostova · Baseline PT 12.9s / INR 1.10'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: header,
        matching: find.text(AppStrings.historyConnectionSynced),
      ),
      findsOneWidget,
    );

    expect(find.text(AppStrings.historyFilterDay), findsOneWidget);
    expect(find.text(AppStrings.historyFilterWeek), findsOneWidget);
    expect(find.text(AppStrings.historyFilterMonth), findsOneWidget);
    expect(find.text(AppStrings.historyMetricPt), findsOneWidget);
    expect(find.text(AppStrings.inrLabel), findsOneWidget);
    expect(find.text(AppStrings.historyTrendsTitle), findsOneWidget);

    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text(AppStrings.historyBaselineLabel), findsOneWidget);
    expect(find.text(AppStrings.historyNormalBandLabel), findsOneWidget);

    final logs = find.byType(MeasurementLogsSection);
    expect(
      find.descendant(
        of: logs,
        matching: find.text(AppStrings.historyLogsTitle),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: logs, matching: find.text('4 entries')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: logs, matching: find.text(AppStrings.statusNormal)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: logs,
        matching: find.text(AppStrings.statusClottingRisk),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: logs,
        matching: find.text(AppStrings.statusBleedingRisk),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: logs, matching: find.text(AppStrings.statusInvalid)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: logs, matching: find.text('PT 13.2 sec • INR 1.13')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: logs, matching: find.text('PT 8.0 sec • INR 0.68')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: logs, matching: find.text('PT 16.0 sec • INR 1.36')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: logs, matching: find.text('PT 0.0 sec • INR --')),
      findsOneWidget,
    );

    // Metric toggle is usable and keeps the chart rendered.
    await tester.tap(find.text(AppStrings.historyMetricPt));
    await tester.pumpAndSettle();
    expect(find.byType(LineChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline shows the Offline pill in the header', (tester) async {
    await pumpHistory(tester, connected: false);

    final header = find.byType(HistoryHeader);
    expect(
      find.descendant(
        of: header,
        matching: find.text(AppStrings.connectionOffline),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: header,
        matching: find.text(AppStrings.historyConnectionSynced),
      ),
      findsNothing,
    );
  });

  testWidgets('empty range shows the empty text and keeps controls usable', (
    tester,
  ) async {
    await pumpHistory(tester, readings: const []);

    expect(find.text(AppStrings.historyNoReadings), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
    expect(find.text(AppStrings.historyFilterDay), findsOneWidget);
    expect(find.text(AppStrings.historyFilterWeek), findsOneWidget);
    expect(find.text(AppStrings.historyFilterMonth), findsOneWidget);
    expect(find.text(AppStrings.historyMetricPt), findsOneWidget);
    expect(find.text('0 entries'), findsOneWidget);
  });

  testWidgets('reserved insights slot builds nothing', (tester) async {
    await pumpHistory(tester);

    expect(find.textContaining('Insight'), findsNothing);
    expect(find.textContaining(RegExp('AI')), findsNothing);
  });

  testWidgets('Show more reveals 10 rows at a time and then disappears', (
    tester,
  ) async {
    await pumpHistory(tester, readings: manyReadings(12));

    expect(find.text('12 entries'), findsOneWidget);
    expect(find.byKey(const ValueKey('h-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('h-9')), findsOneWidget);
    expect(find.byKey(const ValueKey('h-10')), findsNothing);
    expect(find.text(AppStrings.historyShowMore), findsOneWidget);

    await tester.ensureVisible(find.text(AppStrings.historyShowMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.historyShowMore));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('h-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('h-11')), findsOneWidget);
    expect(find.text(AppStrings.historyShowMore), findsNothing);
  });

  testWidgets('switching filters shows readings for the wider range', (
    tester,
  ) async {
    await pumpHistory(
      tester,
      readings: [
        testReading(id: 'today', ptSeconds: 13.2),
        testReading(
          id: 'three-days-ago',
          ptSeconds: 13.0,
          timestamp: testNow.subtract(const Duration(days: 3)),
        ),
      ],
    );

    expect(find.text('1 entry'), findsOneWidget);
    expect(find.byKey(const ValueKey('three-days-ago')), findsNothing);

    await tester.tap(find.text(AppStrings.historyFilterWeek));
    await tester.pumpAndSettle();

    expect(find.text('2 entries'), findsOneWidget);
    expect(find.byKey(const ValueKey('three-days-ago')), findsOneWidget);
  });

  testWidgets(
    'tapping a point shows a tooltip and tapping elsewhere dismisses',
    (tester) async {
      await pumpHistory(
        tester,
        readings: [
          testReading(
            id: 'early',
            ptSeconds: 13.2,
            timestamp: DateTime(2026, 12, 7, 10, 0),
          ),
          testReading(
            id: 'slightly-later',
            ptSeconds: 13.0,
            timestamp: DateTime(2026, 12, 7, 10, 5),
          ),
          testReading(
            id: 'later',
            ptSeconds: 12.9,
            timestamp: DateTime(2026, 12, 7, 10, 10),
          ),
        ],
      );

      await tester.ensureVisible(find.byType(LineChart));
      await tester.pumpAndSettle();
      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final chartData = chartWidget.data;
      final spot = chartData.lineBarsData.first.spots.first;
      final box = tester.renderObject<RenderBox>(find.byType(LineChart));
      final size = box.size;
      final axisLeft = AppDimensions.chartLeftAxisReservedWidth.w;
      final fraction =
          (spot.x - chartData.minX) / (chartData.maxX - chartData.minX);
      final localX = axisLeft + fraction * (size.width - axisLeft);
      await tester.tapAt(box.localToGlobal(Offset(localX, size.height / 2)));
      await tester.pump();

      final tooltip = find.byKey(const Key('history-chart-tooltip'));
      expect(tooltip, findsOneWidget);
      expect(
        find.descendant(
          of: tooltip,
          matching: find.textContaining('PT 13.2 sec'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tooltip, matching: find.textContaining('INR 1.13')),
        findsOneWidget,
      );

      await tester.tapAt(
        box.localToGlobal(Offset(size.width - 8, size.height / 2)),
      );
      await tester.pump();
      expect(find.byKey(const Key('history-chart-tooltip')), findsNothing);
    },
  );

  testWidgets('tab switching activates and deactivates History listeners', (
    tester,
  ) async {
    final harness = await pumpHistory(tester);
    expect(harness.readingRepository.activeSinceListeners, 1);
    expect(harness.readingRepository.sinceWatchCalls, 1);

    await tester.tap(find.text(AppStrings.liveMonitorTabLabel).last);
    await tester.pumpAndSettle();
    expect(harness.readingRepository.activeSinceListeners, 0);

    await tester.tap(find.text(AppStrings.historyTabLabel).last);
    await tester.pumpAndSettle();
    expect(harness.readingRepository.activeSinceListeners, 1);
    expect(harness.readingRepository.sinceWatchCalls, 2);
  });

  for (final size in <Size>[
    const Size(320, 568),
    const Size(390, 844),
    const Size(834, 1112),
  ]) {
    testWidgets('lays out without overflow at ${size.width}x${size.height}', (
      tester,
    ) async {
      await pumpHistory(tester, readings: manyReadings(12), size: size);

      expect(find.text(AppStrings.historyTrendsTitle), findsOneWidget);
      expect(find.text(AppStrings.historyLogsTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
