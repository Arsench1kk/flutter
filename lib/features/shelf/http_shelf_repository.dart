import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

final class HttpShelfRepository implements ShelfRepository {
  const HttpShelfRepository(this._api);
  final ApiClient _api;

  static const _path = '/shelf';

  String _itemPath(String id) {
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id)) {
      throw const BadResponseException('shelf entry: invalid field id');
    }
    return '$_path/$id';
  }

  ShelfEntry _parse(Object? value) =>
      parseResource('shelf entry', () => ShelfEntry.fromJson(value as Json));

  @override
  Future<List<ShelfEntry>> getAll() async {
    final response = await _api.get(_path);
    return parseResource('shelf', () {
      final list = response as List<Object?>;
      return list.map(_parse).toList();
    });
  }

  @override
  Future<ShelfEntry> getById(String id) async =>
      _parse(await _api.get(_itemPath(id)));

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async =>
      _parse(await _api.post(_path, entry.toJson()..remove('id')));

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async =>
      _parse(await _api.put(_itemPath(entry.id), entry.toJson()..remove('id')));

  @override
  Future<void> delete(String id) => _api.delete(_itemPath(id));
}
