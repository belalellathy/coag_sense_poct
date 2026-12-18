import 'package:coag_sense_poct/features/monitoring/models/history_filter.dart';
import 'package:coag_sense_poct/features/monitoring/services/history_range_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Day starts at local midnight of the current local calendar day', () {
    final service = HistoryRangeService(
      clock: () => DateTime(2026, 12, 7, 16, 15),
    );

    expect(service.windowStart(HistoryFilter.day), DateTime(2026, 12, 7));
  });

  test('Day uses local calendar arithmetic on DST-change dates', () {
    for (final at in <DateTime>[
      DateTime(2026, 3, 8, 12, 30),
      DateTime(2026, 3, 29, 12, 30),
      DateTime(2026, 11, 1, 12, 30),
    ]) {
      final service = HistoryRangeService(clock: () => at);
      final start = service.windowStart(HistoryFilter.day);
      expect(start, DateTime(at.year, at.month, at.day));
      expect(start.hour, 0);
      expect(start.minute, 0);
      expect(start.second, 0);
      expect(start.millisecond, 0);
    }
  });

  test('Week and Month are rolling windows of 7 and 30 days', () {
    final now = DateTime(2026, 12, 7, 16, 15);
    final service = HistoryRangeService(clock: () => now);

    expect(
      service.windowStart(HistoryFilter.week),
      now.subtract(const Duration(days: 7)),
    );
    expect(
      service.windowStart(HistoryFilter.month),
      now.subtract(const Duration(days: 30)),
    );
    expect(service.windowEnd(), now);
  });

  test('the boundary instants are included in the window', () {
    final service = HistoryRangeService(
      clock: () => DateTime(2026, 12, 7, 16, 15),
    );
    final start = DateTime(2026, 12, 7);
    final end = DateTime(2026, 12, 7, 16, 15);

    expect(
      service.isInWindow(start, windowStart: start, windowEnd: end),
      isTrue,
    );
    expect(service.isInWindow(end, windowStart: start, windowEnd: end), isTrue);
    expect(
      service.isInWindow(
        start.subtract(const Duration(milliseconds: 1)),
        windowStart: start,
        windowEnd: end,
      ),
      isFalse,
    );
    expect(
      service.isInWindow(
        end.add(const Duration(milliseconds: 1)),
        windowStart: start,
        windowEnd: end,
      ),
      isFalse,
    );
  });

  test('detects a local date change', () {
    final service = HistoryRangeService();

    expect(
      service.hasLocalDateChanged(
        DateTime(2026, 12, 7, 23, 59),
        current: DateTime(2026, 12, 8, 0, 1),
      ),
      isTrue,
    );
    expect(
      service.hasLocalDateChanged(
        DateTime(2026, 12, 7, 0, 1),
        current: DateTime(2026, 12, 7, 23, 59),
      ),
      isFalse,
    );
  });
}
