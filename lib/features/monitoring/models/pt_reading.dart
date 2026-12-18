import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/constants/firebase_paths.dart';
import '../../../core/error/failures.dart';

/// One raw PT reading stored at `pt_readings/{uid}/{readingId}`.
///
/// Immutable and [Equatable]. [fromSnapshotValue] never throws: wrong types,
/// missing required keys and unusable timestamps become a malformed
/// [ReadingsFailure] instead. A stored `inr` value is ignored.
class PtReading extends Equatable {
  const PtReading({
    required this.id,
    required this.ptSeconds,
    required this.timestamp,
    this.impedance,
  });

  /// Realtime Database push id.
  final String id;

  /// Prothrombin time, in seconds.
  final double ptSeconds;

  /// When the device recorded the reading, in UTC.
  final DateTime timestamp;

  /// Optional impedance value. Parsed and stored, not displayed in this phase.
  final double? impedance;

  /// Safely parses one child of `pt_readings/{uid}`.
  ///
  /// Realtime Database maps arrive as `Map<Object?, Object?>`, and numbers may
  /// arrive as `int` or `double`; both are accepted.
  static Either<ReadingsFailure, PtReading> fromSnapshotValue({
    required String id,
    required Object? value,
  }) {
    if (value is! Map) {
      return const Left(ReadingsFailure(ReadingsFailureReason.malformed));
    }

    final rawPt = value[FirebasePaths.ptKey];
    if (rawPt is! num) {
      return const Left(ReadingsFailure(ReadingsFailureReason.malformed));
    }
    final ptSeconds = rawPt.toDouble();
    if (!ptSeconds.isFinite) {
      return const Left(ReadingsFailure(ReadingsFailureReason.malformed));
    }

    final rawTimestamp = value[FirebasePaths.timestampKey];
    if (rawTimestamp is! num) {
      return const Left(ReadingsFailure(ReadingsFailureReason.malformed));
    }
    final timestampValue = rawTimestamp.toDouble();
    if (!timestampValue.isFinite ||
        timestampValue <= 0 ||
        timestampValue != timestampValue.roundToDouble()) {
      return const Left(ReadingsFailure(ReadingsFailureReason.malformed));
    }

    double? impedance;
    final rawImpedance = value[FirebasePaths.impedanceKey];
    if (rawImpedance != null) {
      if (rawImpedance is! num || !rawImpedance.toDouble().isFinite) {
        return const Left(ReadingsFailure(ReadingsFailureReason.malformed));
      }
      impedance = rawImpedance.toDouble();
    }

    return Right(
      PtReading(
        id: id,
        ptSeconds: ptSeconds,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          timestampValue.toInt(),
          isUtc: true,
        ),
        impedance: impedance,
      ),
    );
  }

  @override
  List<Object?> get props => [id, ptSeconds, timestamp, impedance];
}
