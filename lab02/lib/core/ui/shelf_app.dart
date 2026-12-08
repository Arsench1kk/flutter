import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../features/account/auth/auth_state.dart';
import '../../features/account/auth/login_screen.dart';
import '../../features/catalogue/book.dart';
import '../../features/catalogue/book_detail_screen.dart';
import '../../features/catalogue/catalogue_repository.dart';
import '../../features/catalogue/catalogue_state.dart';
import '../../features/account/settings/about_screen.dart';
import '../../features/account/settings/settings_state.dart';
import '../../features/shelf/shelf_entry.dart';
import '../../features/shelf/shelf_form_screen.dart';
import '../../features/shelf/shelf_repository.dart';
import '../../features/shelf/shelf_state.dart';
import 'app_theme.dart';
import 'home_screen.dart';
import 'route_names.dart';

class ShelfApp extends StatelessWidget {
  const ShelfApp({
    required this.catalogue,
    required this.shelf,
    required this.package,
    super.key,
  });

  final CatalogueRepository catalogue;
  final ShelfRepository shelf;
  final PackageInfo package;

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select<AuthState, bool>((auth) => auth.signedIn);
    final dark = context.select<SettingsState, bool>(
      (settings) => settings.dark,
    );
    final query = context.select<SettingsState, String>(
      (settings) => settings.defaultQuery,
    );
    final app = MaterialApp(
      key: ValueKey(signedIn),
      title: 'Reading Shelf',
      debugShowCheckedModeBanner: false,
      theme: shelfTheme(Brightness.light),
      darkTheme: shelfTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const HomeScreen() : const LoginScreen(),
      onGenerateRoute: signedIn ? _route : null,
    );
    if (!signedIn) return app;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final state = CatalogueState(catalogue, query);
            unawaited(state.load());
            return state;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final state = ShelfState(shelf);
            unawaited(state.load());
            return state;
          },
        ),
      ],
      child: app,
    );
  }

  Route<Object?>? _route(RouteSettings route) => switch (route) {
    RouteSettings(
      name: RouteNames.catalogueDetail,
      arguments: final Book book,
    ) =>
      MaterialPageRoute<void>(
        settings: route,
        builder: (_) => BookDetailScreen(book: book),
      ),
    RouteSettings(
      name: RouteNames.shelfForm,
      arguments: final ShelfEntry entry,
    ) =>
      MaterialPageRoute<ShelfEntry>(
        settings: route,
        builder: (_) => ShelfFormScreen(initial: entry),
      ),
    RouteSettings(name: RouteNames.about) => MaterialPageRoute<void>(
      settings: route,
      builder: (_) => AboutScreen(package: package),
    ),
    _ => null,
  };
}
