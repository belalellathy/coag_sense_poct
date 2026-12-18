import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/constants/coagulation_constants.dart';
import '../../../core/constants/firebase_paths.dart';
import '../../../core/constants/history_constants.dart';
import '../../../core/error/failures.dart';
import '../models/pt_reading.dart';
import 'pt_reading_repository.dart';

/// Real-time PT readings from `pt_readings/{uid}`.
///
/// This is one of the only files in the monitoring feature that imports
/// Firebase, and the only place where Realtime Database error codes are read.
class FirebasePtReadingRepository implements PtReadingRepository {
  FirebasePtReadingRepository(this._database);

  final FirebaseDatabase _database;

  @override
  Stream<Either<Failure, List<PtReading>>> watchLatestReadings(
    String uid, {
    int limit = CoagulationConstants.recentReadingsCount,
  }) {
    late final StreamController<Either<Failure, List<PtReading>>> controller;
    StreamSubscription<DatabaseEvent>? subscription;

    void cancelSubscription() {
      final current = subscription;
      subscription = null;
      current?.cancel();
    }

    controller = StreamController<Either<Failure, List<PtReading>>>(
      onListen: () {
        final query = _database
            .ref(FirebasePaths.userPtReadings(uid))
            .orderByChild(FirebasePaths.timestampKey)
            .limitToLast(limit);
        subscription = query.onValue.listen(
          (event) {
            if (controller.isClosed) {
              return;
            }
            controller.add(Right(_parse(event.snapshot)));
          },
          onError: (Object error) {
            if (controller.isClosed) {
              return;
            }
            controller.add(Left(_mapError(error)));
          },
        );
      },
      onCancel: () async {
        cancelSubscription();
      },
    );

    return controller.stream;
  }

  @override
  Stream<Either<Failure, List<PtReading>>> watchReadingsSince(
    String uid,
    DateTime since, {
    int limit = HistoryConstants.historyMaxReadings,
  }) {
    late final StreamController<Either<Failure, List<PtReading>>> controller;
    StreamSubscription<DatabaseEvent>? subscription;

    void cancelSubscription() {
      final current = subscription;
      subscription = null;
      current?.cancel();
    }

    controller = StreamController<Either<Failure, List<PtReading>>>(
      onListen: () {
        final query = _database
            .ref(FirebasePaths.userPtReadings(uid))
            .orderByChild(FirebasePaths.timestampKey)
            .startAt(since.toUtc().millisecondsSinceEpoch)
            .limitToLast(limit);
        subscription = query.onValue.listen(
          (event) {
            if (controller.isClosed) {
              return;
            }
            controller.add(Right(_parse(event.snapshot)));
          },
          onError: (Object error) {
            if (controller.isClosed) {
              return;
            }
            controller.add(Left(_mapError(error)));
          },
        );
      },
      onCancel: () async {
        cancelSubscription();
      },
    );

    return controller.stream;
  }

  /// Drops malformed children silently and keeps invalid-PT children so the
  /// service can classify them later.
  List<PtReading> _parse(DataSnapshot snapshot) {
    final readings = <PtReading>[];
    for (final child in snapshot.children) {
      final key = child.key;
      if (key == null) {
        continue;
      }
      final parsed = PtReading.fromSnapshotValue(id: key, value: child.value);
      parsed.match((_) {}, readings.add);
    }
    readings.sort((a, b) {
      final byTime = a.timestamp.compareTo(b.timestamp);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
    return List<PtReading>.unmodifiable(readings);
  }

  Failure _mapError(Object error) {
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => const ReadingsFailure(
          ReadingsFailureReason.permissionDenied,
        ),
        'network-error' || 'disconnected' => const ReadingsFailure(
          ReadingsFailureReason.networkError,
        ),
        _ => const ReadingsFailure(ReadingsFailureReason.unknown),
      };
    }
    return const ReadingsFailure(ReadingsFailureReason.unknown);
  }
}
