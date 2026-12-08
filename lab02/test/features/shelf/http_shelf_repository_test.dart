import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_shelf/core/api/api_client.dart';
import 'package:reading_shelf/core/storage/secure_store.dart';
import 'package:reading_shelf/features/shelf/fake_shelf_repository.dart';
import 'package:reading_shelf/features/shelf/http_shelf_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('shelf sends GET, POST, PUT, DELETE and uses server values', () async {
    final seen = <String>[];
    final sample = FakeShelfRepository.sample;
    final store = SecureStore(FlutterSecureStorage());
    FlutterSecureStorage.setMockInitialValues({});
    await store.saveToken('integration-demo');
    final transport = MockClient((request) async {
      seen.add('${request.method} ${request.url.path}');
      expect(request.headers['authorization'], 'Bearer integration-demo');
      final payload = sample.toJson();
      if (request.method == 'POST' || request.method == 'PUT') {
        expect(request.headers['content-type'], startsWith('application/json'));
        final fields = jsonDecode(request.body) as Map<String, Object?>;
        expect(fields.containsKey('id'), isFalse);
        expect(fields['title'], sample.title);
      }
      return switch (request.method) {
        'DELETE' => http.Response('', 204),
        'POST' => http.Response(
          jsonEncode({...payload, 'id': 'server-1'}),
          201,
        ),
        'PUT' => http.Response(jsonEncode({...payload, 'pagesRead': 50}), 200),
        'GET' when request.url.path.endsWith('/demo') => http.Response(
          jsonEncode(payload),
          200,
        ),
        _ => http.Response(jsonEncode([payload]), 200),
      };
    });
    final repo = HttpShelfRepository(
      ApiClient(
        transport,
        host: Uri.parse('https://example.com/api/v1'),
        secureStore: store,
        requiresSession: true,
      ),
    );
    expect((await repo.getAll()).single.id, 'demo');
    expect((await repo.getById('demo')).title, sample.title);
    expect((await repo.create(sample.copyWith(id: ''))).id, 'server-1');
    expect((await repo.update(sample)).pagesRead, 50);
    await repo.delete('demo');
    expect(seen, [
      'GET /api/v1/shelf',
      'GET /api/v1/shelf/demo',
      'POST /api/v1/shelf',
      'PUT /api/v1/shelf/demo',
      'DELETE /api/v1/shelf/demo',
    ]);
  });
}
