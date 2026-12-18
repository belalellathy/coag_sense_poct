import 'package:equatable/equatable.dart';

import 'risk_state.dart';

/// One classified reading for the History screen.
///
/// Invalid entries keep their raw PT and timestamp, with null INR and risk.
class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.id,
    required this.timestamp,
    required this.ptSeconds,
    required this.inr,
    required this.riskState,
    required this.isValid,
  });

  final String id;

  /// UTC timestamp of the reading.
  final DateTime timestamp;

  /// Raw prothrombin time in seconds.
  final double ptSeconds;

  /// Computed INR, or null when the PT is outside the plausible bounds.
  final double? inr;

  /// Coagulation risk, or null when the reading is invalid.
  final RiskState? riskState;

  /// True when the PT is inside the inclusive plausible bounds.
  final bool isValid;

  @override
  List<Object?> get props => [
    id,
    timestamp,
    ptSeconds,
    inr,
    riskState,
    isValid,
  ];
}
