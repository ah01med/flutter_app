import 'package:belajarhub/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Login screen renders expected elements', (tester) async {
    await tester.pumpWidget(const BelajarHubApp());
    await tester.pump();

    expect(find.text('Login'), findsNothing); // Ensures case-sensitive checks
    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.text("Don't have an account? Register"), findsOneWidget);
    expect(find.byKey(const Key('emailField')), findsOneWidget);
    expect(find.byKey(const Key('passwordField')), findsOneWidget);
    expect(find.byKey(const Key('loginButton')), findsOneWidget);
  });
}
