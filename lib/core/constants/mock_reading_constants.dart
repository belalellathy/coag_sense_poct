/// Constants used only by the simulated readings repository.
///
/// The mock is active only in debug builds when `USE_MOCK_READINGS` is true.
abstract final class MockReadingConstants {
  /// How often the mock emits the latest five readings.
  static const Duration emissionInterval = Duration(seconds: 10);

  /// Number of readings shown per emission (the latest five).
  // TEMPORARY: testing default, update later
  static const int readingsPerEmission = 5;

  /// PT readings emitted immediately on listen. They cover normal, clotting,
  /// and bleeding outcomes for both anticoagulation ranges, plus one invalid
  /// value. Only PT values are written; the repository computes nothing by hand.
  // TEMPORARY: testing default, update later
  static const List<double> initialPtValues = [12.9, 8.0, 25.0, 40.0, 0.0];

  /// PT values appended on each tick after the initial list. These cover
  /// clotting, normal, and bleeding outcomes for both anticoagulation ranges,
  /// plus one invalid value, then the loop restarts.
  // TEMPORARY: testing default, update later
  static const List<double> scriptedPtValues = [13.1, 8.0, 25.0, 40.0, 0.0];

  /// Spacing between the timestamps of the initial five readings.
  // TEMPORARY: testing default, update later
  static const Duration initialReadingSpacing = Duration(minutes: 1);

  /// Number of readings seeded into the shared mock store.
  // TEMPORARY: testing default, update later
  static const int seededHistoryReadingCount = 60;

  /// Age span of the seeded history, in days.
  // TEMPORARY: testing default, update later
  static const int seededHistorySpanDays = 30;

  /// PT values cycled through the seeded history so every kind appears.
  // TEMPORARY: testing default, update later
  static const List<double> seededHistoryPtValues = [
    13.2,
    8.0,
    25.0,
    40.0,
    0.0,
  ];

  /// Offsets before "now" for seeded readings inside the last three hours,
  /// so the Day filter has data.
  // TEMPORARY: testing default, update later
  static const List<int> seededRecentOffsetsMinutes = [25, 70, 110, 150, 175];

  /// Earlier seeded readings start after this gap before "now".
  // TEMPORARY: testing default, update later
  static const Duration seededOlderStart = Duration(hours: 4);
}
