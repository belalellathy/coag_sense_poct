import 'package:equatable/equatable.dart';

import 'pt_reading.dart';

/// A valid [PtReading] paired with its app-side computed INR (already rounded).
class CoagulationReading extends Equatable {
  const CoagulationReading({required this.reading, required this.inr});

  final PtReading reading;

  /// INR computed by `InrCalculatorService`, rounded to the display decimals.
  final double inr;

  String get id => reading.id;
  double get ptSeconds => reading.ptSeconds;
  DateTime get timestamp => reading.timestamp;

  @override
  List<Object?> get props => [reading, inr];
}
