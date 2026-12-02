import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/features/catalogue/catalogue_screen.dart';
import 'package:reading_shelf/features/catalogue/catalogue_state.dart';
import 'package:reading_shelf/features/catalogue/fake_catalogue_repository.dart';

void main() {
  testWidgets('catalogue displays 503 and Retry restores results', (
    tester,
  ) async {
    final repository = FakeCatalogueRepository()
      ..failNext = const ServerException(503);
    final state = CatalogueState(repository, 'Tolkien');
    await state.load();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: CatalogueScreen())),
      ),
    );
    expect(find.textContaining('HTTP 503'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
  });
}
