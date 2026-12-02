import 'package:flutter_test/flutter_test.dart';
import 'package:interview_counter/main.dart';

void main() {
  testWidgets('both routes share the same counter', (tester) async {
    await tester.pumpWidget(const CounterApp());
    await tester.tap(find.text('Add one'));
    await tester.pump();
    expect(find.text('Count: 1'), findsOneWidget);

    await tester.tap(find.text('Open second screen'));
    await tester.pumpAndSettle();
    expect(find.text('Count: 1'), findsOneWidget);

    await tester.tap(find.text('Add one'));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Count: 2'), findsOneWidget);
  });
}
