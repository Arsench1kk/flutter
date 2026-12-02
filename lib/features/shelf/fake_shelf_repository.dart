import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

final class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({Iterable<ShelfEntry>? entries})
    : _entries = {
        for (final entry in entries ?? [sample]) entry.id: entry,
      };

  static final sample = ShelfEntry(
    id: 'demo',
    workKey: '/works/OL27482W',
    title: 'The Hobbit',
    status: 'Reading',
    pagesRead: 48,
    targetDate: DateTime(2027, 1, 15),
    review: 'Start with chapter four next time.',
  );

  final Map<String, ShelfEntry> _entries;
  int _next = 1;
  ApiException? failNext;

  void _check() {
    final error = failNext;
    failNext = null;
    if (error != null) throw error;
  }

  ShelfEntry _find(String id) =>
      _entries[id] ?? (throw const NotFoundException());

  @override
  Future<List<ShelfEntry>> getAll() async {
    _check();
    return _entries.values.toList();
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    _check();
    return _find(id);
  }

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    _check();
    while (_entries.containsKey('fake-$_next')) {
      _next++;
    }
    final saved = entry.copyWith(id: 'fake-${_next++}');
    return _entries[saved.id] = saved;
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    _check();
    _find(entry.id);
    return _entries[entry.id] = entry;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    _find(id);
    _entries.remove(id);
  }
}
