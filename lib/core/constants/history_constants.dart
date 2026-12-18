/// Limits and page sizes for the History screen.
abstract final class HistoryConstants {
  /// Maximum number of readings fetched for one History window.
  // TEMPORARY: testing default, update later
  static const int historyMaxReadings = 500;

  /// Number of measurement-log rows shown at first.
  // TEMPORARY: testing default, update later
  static const int historyInitialLogCount = 10;

  /// Number of additional log rows revealed by `Show more`.
  // TEMPORARY: testing default, update later
  static const int historyLogPageSize = 10;

  /// Rolling window length in days for the Week filter.
  // TEMPORARY: testing default, update later
  static const int historyWeekDays = 7;

  /// Rolling window length in days for the Month filter.
  // TEMPORARY: testing default, update later
  static const int historyMonthDays = 30;
}
