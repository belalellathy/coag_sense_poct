import 'package:fpdart/fpdart.dart';

import '../../../core/constants/coagulation_constants.dart';
import '../../../core/constants/history_constants.dart';
import '../../../core/error/failures.dart';
import '../models/pt_reading.dart';

/// Streams PT readings from the newest backwards.
///
/// [limit] defaults to the centralized recent-readings count; Phase 4 can ask
/// for more without changing the contract.
abstract interface class PtReadingRepository {
  Stream<Either<Failure, List<PtReading>>> watchLatestReadings(
    String uid, {
    int limit = CoagulationConstants.recentReadingsCount,
  });

  /// Streams readings at or after [since], ascending by timestamp with ties
  /// broken by key. Keeps at most the newest [limit] readings in the window.
  Stream<Either<Failure, List<PtReading>>> watchReadingsSince(
    String uid,
    DateTime since, {
    int limit = HistoryConstants.historyMaxReadings,
  });
}
