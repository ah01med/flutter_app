import 'package:belajarhub/screens/learner/learner_view_tutors.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;

  setUp(() async {
    fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection(colUsers).doc('tutor1').set({
      'displayName': 'Tutor One',
      'subjects': ['Mathematics', 'Physics'],
      'hourlyRate': 60,
      'profileImageUrl': '',
      'role': 'tutor',
    });
  });

  testWidgets('Search screen shows title and tutor card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LearnerViewTutorsScreen(firestore: fakeFirestore),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Available Tutors'), findsOneWidget);
    expect(find.text('Tutor One'), findsOneWidget);
    expect(find.textContaining('Mathematics'), findsOneWidget);
  });
}
