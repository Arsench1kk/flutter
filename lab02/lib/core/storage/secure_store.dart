import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/api_exception.dart';

class SecureStore {
  const SecureStore(this._storage);

  static const _key = 'reading_shelf.session';
  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _run(() => _storage.read(key: _key));

  Future<bool> hasSession() async => (await readToken())?.isNotEmpty ?? false;

  Future<void> saveToken(String token) =>
      _run(() => _storage.write(key: _key, value: token));

  Future<void> clear() => _run(() => _storage.delete(key: _key));

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException {
      throw const StorageException();
    }
  }
}
