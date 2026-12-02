# Package decisions

Versions and dependencies describe the packages pinned in `pubspec.lock`. Pub points are the package-level scores observed on 2 December 2026.

| Package | Publisher | Release date | Platforms | Points | Direct dependencies | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage/versions/11.2.0) 11.2.0 | steenbakker.dev | 2026-09-16 | Android, iOS, Linux, macOS, web, Windows | 160/160 | meta, flutter, flutter_secure_storage_web, flutter_secure_storage_linux, flutter_secure_storage_darwin, flutter_secure_storage_windows, flutter_secure_storage_platform_interface | Keep the demo session in the device keystore/keychain. |
| [http](https://pub.dev/packages/http/versions/1.6.0) 1.6.0 | dart.dev | 2025-11-10 | Android, iOS, Linux, macOS, web, Windows | 160/160 | web, meta, async, http_parser | Inject transport and use MockClient in offline tests. |
| [image_picker](https://pub.dev/packages/image_picker/versions/1.2.4) 1.2.4 | flutter.dev | 2026-10-06 | Android, iOS, Linux, macOS, web, Windows | 160/160 | flutter, image_picker_ios, image_picker_linux, image_picker_macos, image_picker_android, image_picker_for_web, image_picker_windows, image_picker_platform_interface | Launch the native camera for the selected profile photo. |
| [package_info_plus](https://pub.dev/packages/package_info_plus/versions/10.2.2) 10.2.2 | fluttercommunity.dev | 2026-10-01 | Android, iOS, Linux, macOS, web, Windows | 150/160 | ffi, web, http, meta, path, clock, win32, flutter, flutter_web_plugins, package_info_plus_platform_interface | Read the version and build number from the installed package. |
| [path_provider](https://pub.dev/packages/path_provider/versions/2.1.6) 2.1.6 | flutter.dev | 2026-06-15 | Android, iOS, Linux, macOS, Windows | 160/160 | flutter, path_provider_linux, path_provider_android, path_provider_windows, path_provider_foundation, path_provider_platform_interface | Resolve the app Documents directory. |
| [permission_handler](https://pub.dev/packages/permission_handler/versions/12.0.3) 12.0.3 | baseflow.com | 2026-06-01 | Android, iOS, web, Windows | 160/160 | meta, flutter, permission_handler_html, permission_handler_apple, permission_handler_android, permission_handler_windows, permission_handler_platform_interface | Request camera permission and open system settings. |
| [provider](https://pub.dev/packages/provider/versions/6.1.5+1) 6.1.5+1 | dash-overflow.net | 2025-08-19 | Flutter platforms | 150/160 | nested, flutter, collection | Inject feature state and subscribe to just the shelf count. |
| [shared_preferences](https://pub.dev/packages/shared_preferences/versions/2.5.6) 2.5.6 | flutter.dev | 2026-10-05 | Android, iOS, Linux, macOS, web, Windows | 160/160 | flutter, shared_preferences_web, shared_preferences_linux, shared_preferences_android, shared_preferences_windows, shared_preferences_foundation, shared_preferences_platform_interface | Persist theme, the default search and the photo filename. |
| [url_launcher](https://pub.dev/packages/url_launcher/versions/6.3.3) 6.3.3 | flutter.dev | 2026-10-02 | Android, iOS, Linux, macOS, web, Windows | 160/160 | flutter, url_launcher_ios, url_launcher_web, url_launcher_linux, url_launcher_macos, url_launcher_android, url_launcher_windows, url_launcher_platform_interface | Open the book's HTTPS link in the system browser. |
| [flutter_lints](https://pub.dev/packages/flutter_lints/versions/6.0.0) 6.0.0 | flutter.dev | 2025-05-27 | Dart / Flutter tooling | 160/160 | lints | Use Flutter's shared baseline for static analysis. |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons/versions/0.14.4) 0.14.4 | fluttercommunity.dev | 2025-06-10 | Android, iOS, macOS, web, Windows | 150/160 | args, path, yaml, image, cli_util, checked_yaml, json_annotation | Generate adaptive Android and iOS icons from the same artwork. |
| [flutter_native_splash](https://pub.dev/packages/flutter_native_splash/versions/2.4.8) 2.4.8 | jonhanson.net | 2026-05-29 | Android, iOS, web | 150/160 | xml, args, html, meta, path, yaml, image, flutter, ansicolor, universal_io, flutter_web_plugins | Generate native splash resources, including Android 12. |

The Flutter SDK provides both SDK entries, so the pub.dev point system does not apply to them.

| SDK entry | Publisher and release | Platforms | Points | Dependencies | Verdict |
| --- | --- | --- | --- | --- | --- |
| `flutter` | Flutter team, bundled with Flutter 3.47.2 | Flutter platforms | SDK entry | SDK runtime | Use Material, Navigator, Form and ChangeNotifier. |
| `flutter_test` | Flutter team, bundled with Flutter 3.47.2 | Flutter host test runner | SDK entry | Flutter, test_api, matcher and SDK-pinned support libraries | Exercise state and widgets offline. |
