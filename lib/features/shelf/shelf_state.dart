import '../../core/api/api_exception.dart';
import '../../core/ui/feature_state.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

final class ShelfState extends FeatureState {
  ShelfState(this._repository);

  final ShelfRepository _repository;
  List<ShelfEntry> _items = const [];
  ApiException? _error;
  bool _loading = false;
  bool _saving = false;

  List<ShelfEntry> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  bool get busy => _loading || _saving;

  Future<void> load() async {
    if (busy) return;
    _loading = true;
    _error = null;
    changed();
    try {
      _items = List.unmodifiable(await _repository.getAll());
    } on ApiException catch (error) {
      _error = error;
    } finally {
      _loading = false;
      changed();
    }
  }

  Future<ShelfEntry?> open(String id) async {
    if (busy) return null;
    _saving = true;
    changed();
    try {
      return await _repository.getById(id);
    } finally {
      _saving = false;
      changed();
    }
  }

  Future<ShelfEntry?> save(ShelfEntry entry) async {
    if (busy) return null;
    _saving = true;
    changed();
    try {
      final saved = await (entry.id.isEmpty
          ? _repository.create(entry)
          : _repository.update(entry));
      _items = List.unmodifiable([
        for (final item in _items)
          if (item.id == saved.id) saved else item,
        if (!_items.any((item) => item.id == saved.id)) saved,
      ]);
      return saved;
    } finally {
      _saving = false;
      changed();
    }
  }

  Future<void> delete(String id) async {
    if (busy) return;
    _saving = true;
    changed();
    try {
      await _repository.delete(id);
      _items = List.unmodifiable(_items.where((item) => item.id != id));
    } finally {
      _saving = false;
      changed();
    }
  }
}
