import 'package:intl/intl.dart';

import '../constants/app_strings.dart';
import '../constants/chart_constants.dart';
import '../constants/coagulation_constants.dart';

/// Formats monitoring values for display.
///
/// All dates use the explicit `en_US` locale, so the output never depends on
/// the device language or digit shapes. Numeric text stays in ASCII digits.
class ReadingFormatter {
  const ReadingFormatter();

  static final DateFormat _timestampFormat = DateFormat(
    'MMM d, yyyy • hh:mm a',
    'en_US',
  );
  static final DateFormat _dayAxisFormat = DateFormat('HH:mm', 'en_US');
  static final DateFormat _weekAxisFormat = DateFormat('EEE', 'en_US');
  static final DateFormat _monthAxisFormat = DateFormat('MMM d', 'en_US');

  /// `13.2`
  String formatPtValue(double seconds) {
    return seconds.toStringAsFixed(CoagulationConstants.ptDisplayDecimalPlaces);
  }

  /// `13.2 sec`
  String formatPt(double seconds) {
    return '${formatPtValue(seconds)} ${AppStrings.secondsUnit}';
  }

  /// `1.15`
  String formatInr(double inr) {
    return inr.toStringAsFixed(CoagulationConstants.inrDecimalPlaces);
  }

  /// Baseline PT with the unit, for the delta line: `12.9s`
  String formatPtBaseline(double seconds) {
    return '${seconds.toStringAsFixed(CoagulationConstants.ptDisplayDecimalPlaces)}s';
  }

  /// `+0.3s vs 12.9s base`
  String formatPtDelta(double delta, double baselineSeconds) {
    final value = _signed(delta, CoagulationConstants.ptDisplayDecimalPlaces);
    return AppStrings.ptDeltaLine(value, formatPtBaseline(baselineSeconds));
  }

  /// `+0.05 vs 1.10 base`
  String formatInrDelta(double delta, double baselineInr) {
    final value = _signed(delta, CoagulationConstants.inrDecimalPlaces);
    return AppStrings.inrDeltaLine(value, formatInr(baselineInr));
  }

  /// `Dec 7, 2026 • 04:15 PM` in device-local time with the `en_US` locale.
  String formatTimestamp(DateTime timestamp) {
    return _timestampFormat.format(timestamp.toLocal());
  }

  /// Axis tick label with one decimal for both PT and INR.
  String formatAxisTick(double value) {
    return value.toStringAsFixed(ChartConstants.axisTickDecimalPlaces);
  }

  /// `04:15` local time, for the Day filter x-axis.
  String formatDayAxisLabel(DateTime timestamp) {
    return _dayAxisFormat.format(timestamp.toLocal());
  }

  /// `Mon` local abbreviated weekday, for the Week filter x-axis.
  String formatWeekAxisLabel(DateTime timestamp) {
    return _weekAxisFormat.format(timestamp.toLocal());
  }

  /// `Dec 7` local month and day, for the Month filter x-axis.
  String formatMonthAxisLabel(DateTime timestamp) {
    return _monthAxisFormat.format(timestamp.toLocal());
  }

  /// `PT 13.2 sec • INR 1.15`; invalid INR shows `--`.
  String formatHistoryLogLine({required double ptSeconds, double? inr}) {
    return AppStrings.historyLogLine(
      formatPt(ptSeconds),
      inr == null ? AppStrings.emptyValue : formatInr(inr),
    );
  }

  String _signed(double value, int decimalPlaces) {
    final factor = _factor(decimalPlaces);
    final rounded = (value * factor).roundToDouble() / factor;
    if (rounded == 0) {
      return rounded.toStringAsFixed(decimalPlaces);
    }
    final sign = rounded > 0 ? '+' : '-';
    return '$sign${rounded.abs().toStringAsFixed(decimalPlaces)}';
  }

  double _factor(int decimalPlaces) {
    var factor = 1.0;
    for (var i = 0; i < decimalPlaces; i++) {
      factor *= 10;
    }
    return factor;
  }
}
