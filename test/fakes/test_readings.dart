import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';

/// Fixed device-local time used by the monitoring tests.
final DateTime testNow = DateTime(2026, 12, 7, 16, 15);

/// A reading at [testNow] by default, so it is live with the fixed clock.
PtReading testReading({
  String id = 'reading-1',
  double ptSeconds = 13.2,
  DateTime? timestamp,
  double? impedance,
}) {
  return PtReading(
    id: id,
    ptSeconds: ptSeconds,
    timestamp: (timestamp ?? testNow).toUtc(),
    impedance: impedance,
  );
}

/// Five normal readings before [testNow], oldest first.
List<PtReading> testNormalReadings() {
  const ptValues = [12.9, 13.2, 12.5, 13.0, 12.8];
  return [
    for (var i = 0; i < ptValues.length; i++)
      testReading(
        id: 'reading-$i',
        ptSeconds: ptValues[i],
        timestamp: testNow.subtract(Duration(minutes: ptValues.length - 1 - i)),
      ),
  ];
}
