/// Device-local hour boundaries used by the greeting.
abstract final class TimeConstants {
  /// Afternoon starts at 12:00 and evening starts at 17:00.
  static const int afternoonStartHour = 12;
  static const int eveningStartHour = 17;

  /// How often History re-checks the local date and rolling window.
  // TEMPORARY: testing default, update later
  static const Duration historyWindowCheckInterval = Duration(seconds: 60);
}
