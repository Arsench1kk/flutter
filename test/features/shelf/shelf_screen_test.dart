import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/features/shelf/fake_shelf_repository.dart';
import 'package:reading_shelf/features/shelf/shelf_screen.dart';
import 'package:reading_shelf/features/shelf/shelf_state.dart';

void main() {
  testWidgets('shelf displays offline Retry and then asks before deleting', (
    tester,
  ) async {
    final repository = FakeShelfRepository()
      ..failNext = const NoConnectionException();
    final state = ShelfState(repository);
    addTearDown(state.dispose);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          home: Scaffold(body: ShelfScreen(onBrowse: () {})),
        ),
      ),
    );
    expect(find.textContaining('You are offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove entry'));
    await tester.pumpAndSettle();
    expect(find.text('Remove from shelf?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(state.items, hasLength(1));
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove entry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Browse catalogue'), findsOneWidget);
    expect(state.items, isEmpty);
  });
}
