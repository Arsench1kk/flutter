import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/api/api_exception.dart';
import 'core/api/transport.dart';
import 'core/env.dart';
import 'core/storage/catalogue_cache.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_store.dart';
import 'core/ui/shelf_app.dart';
import 'features/account/auth/auth_repository.dart';
import 'features/account/auth/auth_state.dart';
import 'features/catalogue/catalogue_repository.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/catalogue/http_catalogue_repository.dart';
import 'features/account/settings/settings_state.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/http_shelf_repository.dart';
import 'features/shelf/shelf_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const secureStore = SecureStore(FlutterSecureStorage());
  const authRepository = AuthRepository(secureStore);
  final settings = SettingsState(await SettingsStore.open());
  final package = await PackageInfo.fromPlatform();
  var signedIn = false;
  ApiException? authError;
  try {
    signedIn = await authRepository.hasSession();
  } on ApiException catch (error) {
    authError = error;
  }

  final CatalogueRepository catalogue;
  final ShelfRepository shelf;
  if (Env.useFakes) {
    catalogue = FakeCatalogueRepository(offline: Env.simulateOffline)
      ..failNext = Env.failFirstRequest ? const ServerException(503) : null;
    shelf = FakeShelfRepository()
      ..failNext = Env.failFirstRequest ? const NoConnectionException() : null;
  } else {
    final transport = createTransport();
    catalogue = HttpCatalogueRepository(
      ApiClient(transport, host: Uri.https(Env.host), secureStore: secureStore),
      const CatalogueCache(),
    );
    shelf = HttpShelfRepository(
      ApiClient(
        transport,
        host: Env.shelfOrigin,
        secureStore: secureStore,
        requiresSession: true,
      ),
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) =>
              AuthState(authRepository, signedIn: signedIn, error: authError),
        ),
      ],
      child: ShelfApp(catalogue: catalogue, shelf: shelf, package: package),
    ),
  );
}
