import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_shelf/core/api/api_client.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/core/storage/secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const store = SecureStore(FlutterSecureStorage());

  ApiClient client(MockClient transport, {bool authenticated = false}) =>
      ApiClient(
        transport,
        host: Uri.https('example.com'),
        secureStore: store,
        requiresSession: authenticated,
      );

  test('maps 401, 404, other 4xx and 500 to distinct exceptions', () async {
    for (final (code, matcher) in [
      (401, isA<UnauthorizedException>()),
      (404, isA<NotFoundException>()),
      (422, isA<ClientException>().having((e) => e.status, 'status', 422)),
      (500, isA<ServerException>().having((e) => e.status, 'status', 500)),
    ]) {
      final api = client(
        MockClient((_) async => http.Response('ignored', code)),
      );
      await expectLater(api.get('/shelf'), throwsA(matcher));
    }
  });

  test('maps a lost socket to NoConnectionException', () async {
    final api = client(
      MockClient((_) async => throw const SocketException('offline')),
    );
    await expectLater(api.get('/shelf'), throwsA(isA<NoConnectionException>()));
  });

  test('maps malformed JSON and unexpected success statuses', () async {
    final api = client(MockClient((request) async => http.Response('{', 200)));
    await expectLater(api.get('/shelf'), throwsA(isA<BadResponseException>()));
    await expectLater(
      api.post('/shelf', {}),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('only the shelf transport attaches the secure token', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await store.saveToken('session-for-test');
    final requests = <http.Request>[];
    final transport = MockClient((request) async {
      requests.add(request);
      return http.Response('[]', 200);
    });
    await client(transport).get('/search.json', query: {'q': 'The Hobbit'});
    await client(transport, authenticated: true).get('/shelf');
    expect(requests.first.url.queryParameters, {'q': 'The Hobbit'});
    expect(requests.first.headers['authorization'], isNull);
    expect(requests.last.headers['authorization'], 'Bearer session-for-test');
    expect(requests.last.url.scheme, 'https');
    expect(requests.last.followRedirects, isFalse);
  });
}
