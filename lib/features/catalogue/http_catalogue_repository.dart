import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import '../../core/storage/catalogue_cache.dart';
import 'book.dart';
import 'catalogue_repository.dart';
import 'catalogue_result.dart';

final class HttpCatalogueRepository implements CatalogueRepository {
  const HttpCatalogueRepository(this._api, this._cache);

  final ApiClient _api;
  final CatalogueCache _cache;

  @override
  Future<CatalogueResult> search(String query) async {
    try {
      final response = await _api.get(
        '/search.json',
        query: {
          'q': query,
          'fields': 'key,title,author_name,first_publish_year,editions,editions.key,editions.title',
          'limit': '20',
        },
      );
      final books = _parse(response);
      await _cache.write(query, response as Json);
      return CatalogueResult(books);
    } on NoConnectionException {
      final cached = await _cache.read(query);
      if (cached == null) rethrow;
      try {
        return CatalogueResult(_parse(cached), stale: true);
      } on BadResponseException {
        throw const NoConnectionException();
      }
    }
  }

  List<Book> _parse(Object? response) =>
      parseResource('Open Library catalogue', () {
        final object = response as Json;
        return readField('docs', () {
          final docs = object['docs'] as List<Object?>;
          return docs.map((row) => Book.fromJson(row as Json)).toList();
        });
      });
}
