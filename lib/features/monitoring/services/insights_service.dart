import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../models/history_entry.dart';
import '../models/insight.dart';

/// Extension hook for future insight generation.
///
/// Contract only in this phase. It does not produce any UI copy.
abstract interface class InsightsService {
  Future<Either<Failure, Insight?>> analyze({
    required List<HistoryEntry> validEntries,
    required double baselinePt,
    required double baselineInr,
    required bool takingAnticoagulants,
  });
}

/// Default implementation that always returns no insight.
class NoopInsightsService implements InsightsService {
  const NoopInsightsService();

  @override
  Future<Either<Failure, Insight?>> analyze({
    required List<HistoryEntry> validEntries,
    required double baselinePt,
    required double baselineInr,
    required bool takingAnticoagulants,
  }) async {
    return const Right(null);
  }
}
