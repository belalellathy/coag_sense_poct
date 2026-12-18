import 'dart:async';

import 'package:coag_sense_poct/core/constants/coagulation_constants.dart';
import 'package:coag_sense_poct/core/constants/history_constants.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:coag_sense_poct/features/monitoring/repositories/pt_reading_repository.dart';
import 'package:fpdart/fpdart.dart';

/// In-memory readings repository for controller and widget tests.
class FakePtReadingRepository implements PtReadingRepository {
  FakePtReadingRepository({
    this._initialReadings = const [],
    this.emitInitialOnListen = true,
  });

  final List<PtReading> _initialReadings;
  final bool emitInitialOnListen;
  final StreamController<Either<Failure, List<PtReading>>> _controller =
      StreamController<Either<Failure, List<PtReading>>>.broadcast(sync: true);
  final StreamController<Either<Failure, List<PtReading>>> _sinceController =
      StreamController<Either<Failure, List<PtReading>>>.broadcast(sync: true);

  int watchCalls = 0;
  int activeListeners = 0;
  int sinceWatchCalls = 0;
  int activeSinceListeners = 0;
  int maxActiveSinceListeners = 0;
  final List<DateTime> sinceRequests = [];

  @override
  Stream<Either<Failure, List<PtReading>>> watchLatestReadings(
    String uid, {
    int limit = CoagulationConstants.recentReadingsCount,
  }) {
    watchCalls++;
    late final StreamController<Either<Failure, List<PtReading>>> local;
    StreamSubscription<Either<Failure, List<PtReading>>>? subscription;
    local = StreamController<Either<Failure, List<PtReading>>>(
      onListen: () {
        activeListeners++;
        if (emitInitialOnListen) {
          local.add(Right(List<PtReading>.unmodifiable(_initialReadings)));
        }
        subscription = _controller.stream.listen(
          local.add,
          onError: local.addError,
        );
      },
      onCancel: () {
        activeListeners--;
        subscription?.cancel();
        subscription = null;
      },
    );
    return local.stream;
  }

  @override
  Stream<Either<Failure, List<PtReading>>> watchReadingsSince(
    String uid,
    DateTime since, {
    int limit = HistoryConstants.historyMaxReadings,
  }) {
    sinceWatchCalls++;
    sinceRequests.add(since);
    late final StreamController<Either<Failure, List<PtReading>>> local;
    StreamSubscription<Either<Failure, List<PtReading>>>? subscription;
    local = StreamController<Either<Failure, List<PtReading>>>(
      onListen: () {
        activeSinceListeners++;
        if (activeSinceListeners > maxActiveSinceListeners) {
          maxActiveSinceListeners = activeSinceListeners;
        }
        if (emitInitialOnListen) {
          final sinceUtc = since.toUtc();
          final filtered = _initialReadings
              .where((reading) => !reading.timestamp.isBefore(sinceUtc))
              .toList(growable: false);
          local.add(Right(List<PtReading>.unmodifiable(filtered)));
        }
        subscription = _sinceController.stream.listen(
          local.add,
          onError: local.addError,
        );
      },
      onCancel: () {
        activeSinceListeners--;
        subscription?.cancel();
        subscription = null;
      },
    );
    return local.stream;
  }

  void emitReadings(List<PtReading> readings) {
    final list = List<PtReading>.unmodifiable(readings);
    _controller.add(Right(list));
    _sinceController.add(Right(list));
  }

  void emitFailure([
    Failure failure = const ReadingsFailure(ReadingsFailureReason.networkError),
  ]) {
    _controller.add(Left(failure));
    _sinceController.add(Left(failure));
  }

  void emitError() {
    _controller.addError(StateError('stream failed'));
    _sinceController.addError(StateError('stream failed'));
  }

  Future<void> close() async {
    await _controller.close();
    await _sinceController.close();
  }
}
