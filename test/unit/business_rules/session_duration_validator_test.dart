import 'package:belajarhub/utils/business_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isValidSessionDuration', () {
    test('accepts durations within range and interval', () {
      final result = isValidSessionDuration(const Duration(hours: 1));

      expect(result, isTrue);
    });

    test('rejects durations shorter than minimum', () {
      final result = isValidSessionDuration(const Duration(minutes: 20));

      expect(result, isFalse);
    });

    test('rejects durations longer than maximum', () {
      final result = isValidSessionDuration(const Duration(hours: 4));

      expect(result, isFalse);
    });

    test('rejects durations that are not aligned with interval', () {
      final result = isValidSessionDuration(
        const Duration(minutes: 50),
        intervalMinutes: 30,
      );

      expect(result, isFalse);
    });
  });
}
