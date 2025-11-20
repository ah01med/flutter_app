import 'package:belajarhub/utils/business_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculateSessionPrice', () {
    test('returns proportional price for 90-minute session', () {
      final result = calculateSessionPrice(hourlyRate: 80, durationMinutes: 90);

      expect(result, closeTo(120.0, 0.001));
    });

    test('rounds result to two decimals', () {
      final result =
          calculateSessionPrice(hourlyRate: 75.555, durationMinutes: 45);

      expect(result, 56.67);
    });

    test('throws when hourly rate is negative', () {
      expect(
        () => calculateSessionPrice(hourlyRate: -10, durationMinutes: 60),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws when duration is zero or negative', () {
      expect(
        () => calculateSessionPrice(hourlyRate: 60, durationMinutes: 0),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
