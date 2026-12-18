import 'package:equatable/equatable.dart';

import 'risk_state.dart';

/// Lightweight result of the reserved insights extension point.
class Insight extends Equatable {
  const Insight({required this.summary, this.riskState});

  final String summary;
  final RiskState? riskState;

  @override
  List<Object?> get props => [summary, riskState];
}
