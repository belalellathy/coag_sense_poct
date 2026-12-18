import '../../../core/constants/history_constants.dart';
import '../models/history_filter.dart';

/// Computes History time windows in local time.
///
/// Day starts at local midnight using local calendar arithmetic, so DST
/// changes are handled correctly. Week and Month are rolling windows. Pure
/// Dart with an injected clock.
class HistoryRangeService {
  HistoryRangeService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Current local time.
  DateTime now() => _clock().toLocal();

  /// Start of the selected window relative to [at] or the clock.
  ///
  /// Day is local midnight of that calendar day. Week and Month subtract the
  /// centralized day counts from the current instant.
  DateTime windowStart(HistoryFilter filter, {DateTime? at}) {
    final current = (at ?? _clock()).toLocal();
    return switch (filter) {
      HistoryFilter.day => DateTime(current.year, current.month, current.day),
      HistoryFilter.week => current.subtract(
        const Duration(days: HistoryConstants.historyWeekDays),
      ),
      HistoryFilter.month => current.subtract(
        const Duration(days: HistoryConstants.historyMonthDays),
      ),
    };
  }

  /// End of the window, which is the current instant.
  DateTime windowEnd({DateTime? at}) => (at ?? _clock()).toLocal();

  /// The local calendar date of [time], with the time-of-day cleared.
  DateTime localDate(DateTime time) {
    final local = time.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// True when [previous] and [current] fall on different local dates.
  bool hasLocalDateChanged(DateTime previous, {required DateTime current}) {
    return localDate(previous) != localDate(current);
  }

  /// Client-side check: true when [timestamp] is inside the inclusive window.
  bool isInWindow(
    DateTime timestamp, {
    required DateTime windowStart,
    required DateTime windowEnd,
  }) {
    final instant = timestamp.toUtc();
    return !instant.isBefore(windowStart.toUtc()) &&
        !instant.isAfter(windowEnd.toUtc());
  }
}
