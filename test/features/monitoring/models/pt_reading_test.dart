import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/monitoring/models/pt_reading.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PtReading.fromSnapshotValue', () {
    test('accepts int values and stores a UTC timestamp', () {
      final result = PtReading.fromSnapshotValue(
        id: 'abc',
        value: <Object?, Object?>{
          'pt': 13,
          'timestamp': 1765112100000,
          'impedance': 120,
        },
      );

      expect(result.isRight(), isTrue);
      final reading = result.getOrElse(
        (_) => throw StateError('expected a reading'),
      );
      expect(reading.id, 'abc');
      expect(reading.ptSeconds, 13.0);
      expect(
        reading.timestamp,
        DateTime.fromMillisecondsSinceEpoch(1765112100000, isUtc: true),
      );
      expect(reading.timestamp.isUtc, isTrue);
      expect(reading.impedance, 120.0);
    });

    test('accepts double values', () {
      final result = PtReading.fromSnapshotValue(
        id: 'abc',
        value: <Object?, Object?>{'pt': 13.2, 'timestamp': 1765112100000.0},
      );

      expect(result.isRight(), isTrue);
      final reading = result.getOrElse(
        (_) => throw StateError('expected a reading'),
      );
      expect(reading.ptSeconds, 13.2);
      expect(reading.impedance, isNull);
    });

    test('returns malformed for a missing or non-numeric pt', () {
      for (final value in <Object?>[
        <Object?, Object?>{'timestamp': 1765112100000},
        <Object?, Object?>{'pt': '13.2', 'timestamp': 1765112100000},
        null,
        'not a map',
        <Object?, Object?>{'pt': 13.2},
      ]) {
        final result = PtReading.fromSnapshotValue(id: 'abc', value: value);
        expect(result.isLeft(), isTrue);
        result.match(
          (failure) => expect(failure.reason, ReadingsFailureReason.malformed),
          (_) => fail('expected malformed'),
        );
      }
    });

    test('returns malformed for a missing, zero, negative or fractional '
        'timestamp', () {
      for (final timestamp in <Object?>[null, 0, -1, 1765112100000.5, 'x']) {
        final result = PtReading.fromSnapshotValue(
          id: 'abc',
          value: <Object?, Object?>{'pt': 13.2, 'timestamp': timestamp},
        );
        expect(result.isLeft(), isTrue);
      }
    });

    test('accepts a null or missing impedance', () {
      for (final value in <Object?>[
        <Object?, Object?>{'pt': 13.2, 'timestamp': 1},
        <Object?, Object?>{'pt': 13.2, 'timestamp': 1, 'impedance': null},
      ]) {
        final result = PtReading.fromSnapshotValue(id: 'abc', value: value);
        final reading = result.getOrElse(
          (_) => throw StateError('expected a reading'),
        );
        expect(reading.impedance, isNull);
      }
    });

    test('rejects a non-numeric impedance', () {
      final result = PtReading.fromSnapshotValue(
        id: 'abc',
        value: <Object?, Object?>{
          'pt': 13.2,
          'timestamp': 1,
          'impedance': 'high',
        },
      );
      expect(result.isLeft(), isTrue);
    });

    test('ignores a stored inr value', () {
      final result = PtReading.fromSnapshotValue(
        id: 'abc',
        value: <Object?, Object?>{'pt': 13.2, 'timestamp': 1, 'inr': 9.99},
      );

      final reading = result.getOrElse(
        (_) => throw StateError('expected a reading'),
      );
      expect(reading.ptSeconds, 13.2);
      expect(reading.props, isNot(contains(9.99)));
    });
  });
}
