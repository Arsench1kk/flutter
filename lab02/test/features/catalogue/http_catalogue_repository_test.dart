import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_shelf/core/api/api_client.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/core/storage/catalogue_cache.dart';
import 'package:reading_shelf/core/storage/secure_store.dart';
import 'package:reading_shelf/features/catalogue/fake_catalogue_repository.dart';
import 'package:reading_shelf/features/catalogue/http_catalogue_repository.dart';

void main() {
  late Directory directory;
  setUp(
    () async =>
        directory = await Directory.systemTemp.createTemp('catalogue-test'),
  );
  tearDown(() async => directory.delete(recursive: true));

  HttpCatalogueRepository repository(MockClient transport) =>
      HttpCatalogueRepository(
        ApiClient(
          transport,
          host: Uri.https('openlibrary.org'),
          secureStore: const SecureStore(FlutterSecureStorage()),
        ),
        CatalogueCache(directory: () async => directory),
      );

  test('stores successful search on disk and returns stale only offline for the same query', () async {
    final online = repository(
      MockClient((request) async {
        expect(request.url.path, '/search.json');
        expect(request.url.queryParameters['q'], 'Tolkien');
        return http.Response(
          jsonEncode({
            'docs': [FakeCatalogueRepository.books.first.toJson()],
          }),
          200,
        );
      }),
    );
    expect((await online.search('Tolkien')).stale, isFalse);
    final offline = repository(
      MockClient((_) async => throw const SocketException('no network')),
    );
    final cached = await offline.search('Tolkien');
    expect(cached.stale, isTrue);
    expect(cached.books.single.title, 'The Hobbit');
    await expectLater(
      offline.search('Austen'),
      throwsA(isA<NoConnectionException>()),
    );
    final failed = repository(MockClient((_) async => http.Response('', 503)));
    await expectLater(
      failed.search('Tolkien'),
      throwsA(isA<ServerException>()),
    );
  });

  test('wrong JSON field gives the resource and field', () async {
    final repo = repository(
      MockClient(
        (_) async => http.Response(
          '{"docs":[{"key":"/works/OL1W","title":"Book","first_publish_year":"1900"}]}',
          200,
        ),
      ),
    );
    await expectLater(
      repo.search('Book'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(
            contains('Open Library catalogue'),
            contains('first_publish_year'),
          ),
        ),
      ),
    );
  });
}
