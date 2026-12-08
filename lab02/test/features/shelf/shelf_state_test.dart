import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/features/shelf/fake_shelf_repository.dart';
import 'package:reading_shelf/features/shelf/shelf_entry.dart';
import 'package:reading_shelf/features/shelf/shelf_repository.dart';
import 'package:reading_shelf/features/shelf/shelf_state.dart';

void main() {
  test('loads data and mutates the list after successful CRUD', () async {
    final state = ShelfState(FakeShelfRepository());
    addTearDown(state.dispose);
    await state.load();
    final sample = state.items.single;
    final created = await state.save(
      sample.copyWith(id: '', title: 'A new book'),
    );
    expect(created?.id, 'fake-1');
    expect(state.items.length, 2);
    await state.save(sample.copyWith(pagesRead: 49));
    expect(state.items.first.pagesRead, 49);
    await state.delete(sample.id);
    expect(state.items.single.title, 'A new book');
  });

  test('surfaces offline and keeps items on a failed delete', () async {
    final repository = FakeShelfRepository()
      ..failNext = const NoConnectionException();
    final state = ShelfState(repository);
    addTearDown(state.dispose);
    await state.load();
    expect(state.error, isA<NoConnectionException>());
    await state.load();
    repository.failNext = const NoConnectionException();
    await expectLater(
      state.delete('demo'),
      throwsA(isA<NoConnectionException>()),
    );
    expect(state.items.single.id, 'demo');
  });

  test(
    'two saves while pending send one request and use the returned item',
    () async {
      final repository = _PendingShelf();
      final state = ShelfState(repository);
      addTearDown(state.dispose);
      final draft = FakeShelfRepository.sample.copyWith(id: '');
      final first = state.save(draft);
      expect(await state.save(draft), isNull);
      expect(repository.writes, 1);
      repository.response.complete(
        draft.copyWith(id: 'backend-id', pagesRead: 100),
      );
      await first;
      expect(state.items.single.id, 'backend-id');
      expect(state.items.single.pagesRead, 100);
    },
  );
}

class _PendingShelf implements ShelfRepository {
  final response = Completer<ShelfEntry>();
  int writes = 0;

  @override
  Future<ShelfEntry> create(ShelfEntry entry) {
    writes++;
    return response.future;
  }

  @override
  Future<List<ShelfEntry>> getAll() async => [];

  @override
  Future<ShelfEntry> getById(String id) async => throw UnimplementedError();

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async =>
      throw UnimplementedError();

  @override
  Future<void> delete(String id) async => throw UnimplementedError();
}
