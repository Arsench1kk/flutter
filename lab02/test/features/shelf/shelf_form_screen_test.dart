import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_shelf/features/shelf/fake_shelf_repository.dart';
import 'package:reading_shelf/features/shelf/shelf_entry.dart';
import 'package:reading_shelf/features/shelf/shelf_form_screen.dart';
import 'package:reading_shelf/features/shelf/shelf_state.dart';

void main() {
  testWidgets(
    'clean Back exits, dirty Back asks and Save returns the server item',
    (tester) async {
      final state = ShelfState(FakeShelfRepository());
      addTearDown(state.dispose);
      ShelfEntry? result;
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: FilledButton(
                  onPressed: () async {
                    result = await Navigator.push<ShelfEntry>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShelfFormScreen(
                          initial: FakeShelfRepository.sample.copyWith(id: ''),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open form'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open form'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
      expect(find.text('Open form'), findsOneWidget);

      await tester.tap(find.text('Open form'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'A changed title',
      );
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();

      final save = find.text('Save entry');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
      expect(find.text('Open form'), findsOneWidget);
      expect(result?.id, 'fake-1');
      expect(result?.title, 'A changed title');
    },
  );
}
