import 'package:belajarhub/models/user_model.dart';
import 'package:belajarhub/utils/business_rules.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('filterTutors', () {
    final tutors = [
      UserModel(
        uid: '1',
        email: 'a@learner.com',
        displayName: 'Alice',
        role: UserRole.tutor,
        verified: true,
        subjects: const ['Mathematics', 'Physics'],
        hourlyRate: 45,
      ),
      UserModel(
        uid: '2',
        email: 'b@learner.com',
        displayName: 'Bob',
        role: UserRole.tutor,
        verified: false,
        subjects: const ['Biology'],
        hourlyRate: 55,
      ),
      UserModel(
        uid: '3',
        email: 'c@learner.com',
        displayName: 'Charlie',
        role: UserRole.tutor,
        verified: true,
        subjects: const ['Mathematics'],
        hourlyRate: 30,
      ),
    ];

    test('returns tutors matching subject and price filters', () {
      final results = filterTutors(
        tutors: tutors,
        subjectKeyword: 'math',
        maxHourlyRate: 40,
      );

      expect(results.map((t) => t.uid), equals(['3']));
    });

    test('returns tutors matching only subject filter', () {
      final results = filterTutors(
        tutors: tutors,
        subjectKeyword: 'bio',
      );

      expect(results.map((t) => t.uid), equals(['2']));
    });

    test('returns tutors matching only price filter', () {
      final results = filterTutors(
        tutors: tutors,
        maxHourlyRate: 50,
      );

      expect(results.map((t) => t.uid), equals(['1', '3']));
    });

    test('returns all tutors when filters are empty', () {
      final results = filterTutors(tutors: tutors);

      expect(results.length, tutors.length);
    });
  });
}
