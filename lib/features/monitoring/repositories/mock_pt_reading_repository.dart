import 'package:fpdart/fpdart.dart';

import '../../../core/constants/coagulation_constants.dart';
import '../../../core/constants/history_constants.dart';
import '../../../core/constants/mock_reading_constants.dart';
import '../../../core/error/failures.dart';
import '../models/pt_reading.dart';
import 'mock_readings_store.dart';
import 'pt_reading_repository.dart';

/// Scripted readings used only in debug builds with `USE_MOCK_READINGS`.
///
/// Both streams derive from the shared [MockReadingsStore]. Each emits the
/// current snapshot immediately and on every append. The shared timer stops
/// when the last stream listener is cancelled.
class MockPtReadingRepository implements PtReadingRepository {
  MockPtReadingRepository({
    DateTime Function()? clock,
    Duration interval = MockReadingConstants.emissionInterval,
    MockReadingsStore? store,
  }) : _store = store ?? MockReadingsStore(clock: clock, interval: interval);

  final MockReadingsStore _store;

  /// True while the mock is emitting. Exposed for the cleanup test.
  bool get hasActiveTimer => _store.hasActiveTimer;

  /// The shared store used by this repository.
  MockReadingsStore get store => _store;

  @override
  Stream<Either<Failure, List<PtReading>>> watchLatestReadings(
    String uid, {
    int limit = CoagulationConstants.recentReadingsCount,
  }) {
    return _store.watchAll().map((all) {
      final start = all.length > limit ? all.length - limit : 0;
      return Right(List<PtReading>.unmodifiable(all.sublist(start)));
    });
  }

  @override
  Stream<Either<Failure, List<PtReading>>> watchReadingsSince(
    String uid,
    DateTime since, {
    int limit = HistoryConstants.historyMaxReadings,
  }) {
    final sinceUtc = since.toUtc();
    return _store.watchAll().map((all) {
      final inWindow = all
          .where((reading) => !reading.timestamp.isBefore(sinceUtc))
          .toList();
      final start = inWindow.length > limit ? inWindow.length - limit : 0;
      return Right(List<PtReading>.unmodifiable(inWindow.sublist(start)));
    });
  }
}
