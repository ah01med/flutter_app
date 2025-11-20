import 'package:belajarhub/utils/business_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('deductWalletCredits', () {
    test('deducts balance with precise rounding', () {
      final result = deductWalletCredits(
        currentBalance: 100.0,
        deduction: 33.335,
      );

      expect(result, 66.67);
    });

    test('throws when deduction exceeds balance', () {
      expect(
        () => deductWalletCredits(currentBalance: 10, deduction: 20),
        throwsA(isA<StateError>()),
      );
    });

    test('throws when deduction is negative', () {
      expect(
        () => deductWalletCredits(currentBalance: 50, deduction: -5),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws when balance is negative', () {
      expect(
        () => deductWalletCredits(currentBalance: -1, deduction: 1),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
