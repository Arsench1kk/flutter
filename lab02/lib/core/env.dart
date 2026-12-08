import 'package:flutter/foundation.dart';

abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const host = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const simulateOffline = bool.fromEnvironment('FAKE_OFFLINE');
  static const failFirstRequest = bool.fromEnvironment('FAKE_FAIL_FIRST');
  static const _shelfOrigin = String.fromEnvironment('SHELF_ORIGIN');

  static Uri? get shelfOrigin {
    final origin = Uri.tryParse(_shelfOrigin);
    if (origin == null ||
        origin.host.isEmpty ||
        origin.userInfo.isNotEmpty ||
        origin.hasQuery ||
        origin.hasFragment) {
      return null;
    }
    if (origin.scheme == 'https') return origin;
    if (kDebugMode &&
        origin.scheme == 'http' &&
        const {'10.0.2.2', '127.0.0.1'}.contains(origin.host)) {
      return origin;
    }
    return null;
  }
}
