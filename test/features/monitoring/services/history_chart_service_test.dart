import 'package:coag_sense_poct/core/constants/coagulation_constants.dart';
import 'package:coag_sense_poct/features/monitoring/models/history_entry.dart';
import 'package:coag_sense_poct/features/monitoring/models/history_filter.dart';
import 'package:coag_sense_poct/features/monitoring/models/history_metric.dart';
import 'package:coag_sense_poct/features/monitoring/models/risk_state.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_chart_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

HistoryEntry validEntry({
  required String id,
  required DateTime timestamp,
  required double pt,
  required double inr,
}) {
  return HistoryEntry(
    id: id,
    timestamp: timestamp.toUtc(),
    ptSeconds: pt,
    inr: inr,
    riskState: RiskState.normal,
    isValid: true,
  );
}

HistoryEntry invalidEntry({required String id, required DateTime timestamp}) {
  return HistoryEntry(
    id: id,
    timestamp: timestamp.toUtc(),
    ptSeconds: 0,
    inr: null,
    riskState: null,
    isValid: false,
  );
}

DateTime localTime(int day) => DateTime(2026, 12, day, 10);

const HistoryChartService service = HistoryChartService();

void main() {
  final windowStart = DateTime(2026, 12, 7);
  final windowEnd = DateTime(2026, 12, 7, 16, 15);

  test('invalid entries are excluded from plotted points', () {
    final data = service.buildChartData(
      entries: [
        validEntry(id: 'valid', timestamp: localTime(7), pt: 13.2, inr: 1.13),
        invalidEntry(id: 'invalid', timestamp: localTime(7)),
      ],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );

    expect(data.points, hasLength(1));
    expect(data.points.single.entry.id, 'valid');
  });

  test('points are ascending by time', () {
    final data = service.buildChartData(
      entries: [
        validEntry(
          id: 'later',
          timestamp: DateTime(2026, 12, 7, 14),
          pt: 13.0,
          inr: 1.11,
        ),
        validEntry(
          id: 'earlier',
          timestamp: DateTime(2026, 12, 7, 10),
          pt: 12.9,
          inr: 1.1,
        ),
      ],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );

    expect(data.points.map((point) => point.entry.id), ['earlier', 'later']);
    expect(data.points.first.x, lessThan(data.points.last.x));
  });

  test('y-domains are independent per metric', () {
    final entries = [
      validEntry(
        id: 'a',
        timestamp: DateTime(2026, 12, 7, 10),
        pt: 13.2,
        inr: 1.13,
      ),
    ];
    final inrData = service.buildChartData(
      entries: entries,
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );
    final ptData = service.buildChartData(
      entries: entries,
      metric: HistoryMetric.pt,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );

    expect(inrData.yMax, lessThan(5));
    expect(ptData.yMin, greaterThan(5));
    expect(inrData.baseline, 1.1);
    expect(ptData.baseline, 12.9);
  });

  test('INR domain includes the Normal band matching anticoagulant state', () {
    final entries = [
      validEntry(
        id: 'a',
        timestamp: DateTime(2026, 12, 7, 10),
        pt: 13.2,
        inr: 1.13,
      ),
    ];

    final off = service.buildChartData(
      entries: entries,
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );
    final on = service.buildChartData(
      entries: entries,
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 2.5,
      takingAnticoagulants: true,
    );

    expect(off.normalBandMin, CoagulationConstants.normalInrMinimum);
    expect(off.normalBandMax, CoagulationConstants.normalInrMaximum);
    expect(on.normalBandMin, CoagulationConstants.anticoagulatedInrMinimum);
    expect(on.normalBandMax, CoagulationConstants.anticoagulatedInrMaximum);
    expect(off.yMin, lessThanOrEqualTo(CoagulationConstants.normalInrMinimum));
    expect(
      off.yMax,
      greaterThanOrEqualTo(CoagulationConstants.normalInrMaximum),
    );
    expect(
      on.yMin,
      lessThanOrEqualTo(CoagulationConstants.anticoagulatedInrMinimum),
    );
    expect(
      on.yMax,
      greaterThanOrEqualTo(CoagulationConstants.anticoagulatedInrMaximum),
    );
  });

  test('PT has a baseline line but no Normal band', () {
    final data = service.buildChartData(
      entries: const [],
      metric: HistoryMetric.pt,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );

    expect(data.hasNormalBand, isFalse);
    expect(data.normalBandMin, isNull);
    expect(data.normalBandMax, isNull);
    expect(data.baseline, 12.9);
  });

  test('handles zero, one and identical-value datasets without collapsing', () {
    final zero = service.buildChartData(
      entries: const [],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );
    expect(zero.points, isEmpty);
    expect(zero.yMax, greaterThan(zero.yMin));
    expect(zero.xMax, greaterThanOrEqualTo(zero.xMin));
    expect(zero.yTicks, isNotEmpty);

    final one = service.buildChartData(
      entries: [
        validEntry(
          id: 'one',
          timestamp: DateTime(2026, 12, 7, 12),
          pt: 13.0,
          inr: 1.11,
        ),
      ],
      metric: HistoryMetric.pt,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );
    expect(one.points, hasLength(1));
    expect(one.yMax, greaterThan(one.yMin));

    final identical = service.buildChartData(
      entries: [
        for (var i = 0; i < 3; i++)
          validEntry(
            id: 'same-$i',
            timestamp: DateTime(2026, 12, 7, 10 + i),
            pt: 13.0,
            inr: 1.11,
          ),
      ],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.11,
      takingAnticoagulants: false,
    );
    expect(identical.points, hasLength(3));
    expect(identical.yMax, greaterThan(identical.yMin));
  });

  test('generates ascending ticks inside the y-domain', () {
    final data = service.buildChartData(
      entries: [
        validEntry(
          id: 'a',
          timestamp: DateTime(2026, 12, 7, 10),
          pt: 13.2,
          inr: 1.13,
        ),
      ],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: windowStart,
      windowEnd: windowEnd,
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );

    expect(data.yTicks.length, greaterThanOrEqualTo(2));
    for (var i = 0; i < data.yTicks.length; i++) {
      expect(data.yTicks[i], greaterThanOrEqualTo(data.yMin - 0.001));
      expect(data.yTicks[i], lessThanOrEqualTo(data.yMax + 0.001));
      if (i > 0) {
        expect(data.yTicks[i], greaterThan(data.yTicks[i - 1]));
      }
    }
  });

  test('x-axis labels use en_US formats per filter', () {
    final originalLocale = Intl.defaultLocale;
    addTearDown(() => Intl.defaultLocale = originalLocale);
    Intl.defaultLocale = 'fr_FR';

    final day = service.buildChartData(
      entries: const [],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.day,
      windowStart: DateTime(2026, 12, 7),
      windowEnd: DateTime(2026, 12, 7, 16),
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );
    expect(day.xTicks.first.label, '00:00');
    expect(day.xTicks.last.label, '16:00');

    final week = service.buildChartData(
      entries: const [],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.week,
      windowStart: DateTime(2026, 12, 7),
      windowEnd: DateTime(2026, 12, 14),
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );
    expect(week.xTicks.first.label, 'Mon');
    expect(week.xTicks.last.label, 'Mon');

    final month = service.buildChartData(
      entries: const [],
      metric: HistoryMetric.inr,
      filter: HistoryFilter.month,
      windowStart: DateTime(2026, 11, 7),
      windowEnd: DateTime(2026, 12, 7),
      baselinePt: 12.9,
      baselineInr: 1.1,
      takingAnticoagulants: false,
    );
    expect(month.xTicks.first.label, 'Nov 7');
    expect(month.xTicks.last.label, 'Dec 7');
    expect(month.xTicks, hasLength(5));
  });
}
