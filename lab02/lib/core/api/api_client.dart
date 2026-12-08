import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

final class ApiClient {
  const ApiClient(
    this._client, {
    required this.host,
    required this._secureStore,
    this.requiresSession = false,
  });

  final http.Client _client;
  final Uri? host;
  final SecureStore _secureStore;
  final bool requiresSession;
  static const _timeout = Duration(seconds: 10);

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query, expected: const {200});

  Future<Object?> post(String path, Map<String, Object?> body) =>
      _send('POST', path, body: body, expected: const {201});

  Future<Object?> put(String path, Map<String, Object?> body) =>
      _send('PUT', path, body: body, expected: const {200});

  Future<void> delete(String path) async {
    await _send('DELETE', path, expected: const {200, 204});
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
    required Set<int> expected,
  }) async {
    final origin = host;
    if (origin == null) throw const ConfigurationException();
    final basePath = origin.path.replaceFirst(RegExp(r'/+$'), '');
    final requestPath = '$basePath$path';
    final uri = kDebugMode && origin.scheme == 'http'
        ? Uri.http(origin.authority, requestPath, query)
        : Uri.https(origin.authority, requestPath, query);
    final request = http.Request(method, uri)..followRedirects = false;
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    if (requiresSession) {
      final token = await _secureStore.readToken();
      if (token == null || token.isEmpty) throw const UnauthorizedException();
      request.headers['Authorization'] = 'Bearer $token';
    }

    final watch = Stopwatch()..start();
    int? status;
    try {
      final response = await (() async {
        final streamed = await _client.send(request);
        status = streamed.statusCode;
        return http.Response.fromStream(streamed);
      })().timeout(_timeout);
      _check(response.statusCode, expected);
      return method == 'DELETE' ? null : _decode(response.bodyBytes);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      if (kDebugMode) {
        log(
          '$method $path ${status ?? 'no response'} ${watch.elapsedMilliseconds} ms',
          name: 'api',
        );
      }
    }
  }

  void _check(int status, Set<int> expected) {
    if (expected.contains(status)) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 400 && status < 500) throw ClientException(status);
    if (status >= 500 && status < 600) throw ServerException(status);
    throw BadResponseException('Unexpected HTTP status $status');
  }

  Object? _decode(Uint8List body) {
    try {
      return jsonDecode(utf8.decode(body));
    } on FormatException {
      throw const BadResponseException('Invalid JSON in the response body');
    }
  }
}
