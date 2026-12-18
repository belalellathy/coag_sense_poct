import 'package:coag_sense_poct/core/utils/reading_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

void main() {
  const formatter = ReadingFormatter();

  test('formats PT with one decimal and the sec unit', () {
    expect(formatter.formatPtValue(13.2), '13.2');
    expect(formatter.formatPt(13.2), '13.2 sec');
  });

  test('formats INR with two decimals', () {
    expect(formatter.formatInr(1.15), '1.15');
    expect(formatter.formatInr(2), '2.00');
  });

  test('formats signed PT deltas', () {
    expect(formatter.formatPtDelta(0.3, 12.9), '+0.3s vs 12.9s base');
    expect(formatter.formatPtDelta(-0.3, 13.2), '-0.3s vs 13.2s base');
    expect(formatter.formatPtDelta(0, 12.9), '0.0s vs 12.9s base');
  });

  test('formats signed INR deltas', () {
    expect(formatter.formatInrDelta(0.05, 1.10), '+0.05 vs 1.10 base');
    expect(formatter.formatInrDelta(-0.05, 1.15), '-0.05 vs 1.15 base');
    expect(formatter.formatInrDelta(0, 1.10), '0.00 vs 1.10 base');
  });

  test(
    'formats a local timestamp in en_US regardless of the default locale',
    () {
      final originalLocale = Intl.defaultLocale;
      addTearDown(() => Intl.defaultLocale = originalLocale);
      Intl.defaultLocale = 'fr_FR';

      final local = DateTime(2026, 12, 7, 16, 15);

      expect(
        formatter.formatTimestamp(local.toUtc()),
        'Dec 7, 2026 • 04:15 PM',
      );
    },
  );

  test('formats chart axis values with one decimal', () {
    expect(formatter.formatAxisTick(1.1), '1.1');
    expect(formatter.formatAxisTick(12.94), '12.9');
  });

  test('formats History x-axis labels in en_US per filter', () {
    final originalLocale = Intl.defaultLocale;
    addTearDown(() => Intl.defaultLocale = originalLocale);
    Intl.defaultLocale = 'fr_FR';

    final local = DateTime(2026, 12, 7, 16, 15);
    expect(formatter.formatDayAxisLabel(local), '16:15');
    expect(formatter.formatWeekAxisLabel(local), 'Mon');
    expect(formatter.formatMonthAxisLabel(local), 'Dec 7');
  });

  test('formats History log rows including invalid INR', () {
    expect(
      formatter.formatHistoryLogLine(ptSeconds: 13.2, inr: 1.15),
      'PT 13.2 sec • INR 1.15',
    );
    expect(formatter.formatHistoryLogLine(ptSeconds: 0), 'PT 0.0 sec • INR --');
  });
}
