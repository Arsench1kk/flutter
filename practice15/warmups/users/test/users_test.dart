import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interview_users/main.dart';

void main() {
  testWidgets('loading, data, error, retry and empty are visible', (
    tester,
  ) async {
    await tester.pumpWidget(const UsersApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Amina'), findsOneWidget);

    await tester.tap(find.text('Simulate failure'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load users'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Daniyar'), findsOneWidget);

    await tester.tap(find.text('Simulate empty'));
    await tester.pumpAndSettle();
    expect(find.text('No users'), findsOneWidget);
  });
}
