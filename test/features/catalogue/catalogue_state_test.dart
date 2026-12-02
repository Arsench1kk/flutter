import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/features/catalogue/catalogue_repository.dart';
import 'package:reading_shelf/features/catalogue/catalogue_result.dart';
import 'package:reading_shelf/features/catalogue/catalogue_state.dart';
import 'package:reading_shelf/features/catalogue/fake_catalogue_repository.dart';

void main() {
  test('publishes data and preserves the repository stale flag', () async {
    final state = CatalogueState(
      FakeCatalogueRepository(offline: true),
      'Tolkien',
    );
    addTearDown(state.dispose);
    final load = state.load('Hobbit');
    expect(state.loading, isTrue);
    await load;
    expect(state.books.single.title, 'The Hobbit');
    expect(state.stale, isTrue);
    expect(state.loading, isFalse);
  });

  test('publishes offline without inventing cached data', () async {
    final fake = FakeCatalogueRepository()
      ..failNext = const NoConnectionException();
    final state = CatalogueState(fake, 'Tolkien');
    addTearDown(state.dispose);
    await state.load();
    expect(state.error, isA<NoConnectionException>());
    expect(state.stale, isFalse);
  });

  test(
    'guards duplicate loads and ignores notifications after disposal',
    () async {
      final fake = _PendingCatalogue();
      final state = CatalogueState(fake, 'Tolkien');
      var notifications = 0;
      state.addListener(() => notifications++);
      final first = state.load();
      await state.load();
      expect(fake.calls, 1);
      state.dispose();
      fake.response.complete(CatalogueResult([]));
      await first;
      expect(notifications, 1);
    },
  );
}

class _PendingCatalogue implements CatalogueRepository {
  final response = Completer<CatalogueResult>();
  int calls = 0;

  @override
  Future<CatalogueResult> search(String query) {
    calls++;
    return response.future;
  }
}
