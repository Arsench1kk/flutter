# Reading Shelf

Reading Shelf is a Flutter app for finding books in Open Library and tracking reading plans in a personal shelf. Search runs on the public API. Shelf entries support create, read, edit and delete through a separate REST resource. The last successful catalogue search, session, theme and profile photo survive an app restart.

<img src="docs/catalogue.png" alt="Catalogue search results on Android" width="255">
<img src="docs/shelf.png" alt="Personal shelf on Android" width="255">

## Run

Use Flutter 3.47.2 / Dart 3.13.2. Open this directory as a Flutter project in Android Studio.

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

Demo sign-in is `reader@example.com` with `read1234`. Fake repositories run without an internet connection. With the Flutter SDK and packages cached, use `flutter pub get --offline` followed by `flutter run --no-pub --dart-define=USE_FAKES=true` on the defence machine. Fake shelf edits last for the running process. Try `--dart-define=FAKE_OFFLINE=true` along with `USE_FAKES=true` to demonstrate a simulated stale catalogue. Use `flutter run --dart-define-from-file=env/defence.errors.json` for a first catalogue 503 and a first shelf connection failure. Retry loads the fixture data. Read the [defence guide](docs/defence.md) for a walkthrough and likely questions.

For the live catalogue and a local shelf, start the mock in a second terminal:

```sh
./tool/mock.sh
```

From another terminal:

```sh
flutter run --dart-define-from-file=env/local.android.json
```

Use `env/local.ios.json` for the iOS simulator. The Android emulator connects to the host at `10.0.2.2:3000`. The Postman requests on the Mac use `127.0.0.1:3000`. The mock persists its demo rows in `mock/db.local.json`.

## Architecture

1. `main.dart` resolves package metadata, session and preferences, then injects real or fake repositories.
2. `ApiClient` owns URI construction, the 10-second timeout, secure auth headers, status mapping and JSON decoding.
3. `CatalogueRepository` parses books and serves cached data on a connection failure. `ShelfRepository` implements CRUD for plans.
4. Feature providers own the loading, error and data states. Widgets render the state and submit actions.
5. `SecureStore` holds the session. Preferences hold small settings and the photo filename. Documents holds the catalogue and photo.

## Checks

```text
$ flutter analyze --no-pub
No issues found!

$ dart format --output=none --set-exit-if-changed .
Formatted 54 files (0 changed).

$ flutter test --no-pub -r expanded
00:04 +24: All tests passed!
```

`./tool/check_layers.sh` exits successfully with no output. The tests use fakes, MockClient and temporary test fixtures. The Android emulator also ran live Open Library search, local shelf creation and editing, an [offline cold start](docs/offline.png) from the catalogue cache, and [camera denial](docs/camera-denied.png). Both signed APKs were installed in airplane mode. The update retained the session and signing out returned to login after a cold start. The [login screen](docs/ios-login.png) launched on the iOS simulator. See the [Postman collection](docs/reading-shelf.postman_collection.json), the [Newman transcript](docs/newman-run.txt) and its [catalogue](docs/newman-catalogue.png) and [CRUD](docs/newman-shelf.png) response captures, [package decisions](docs/packages.md) and the [stack trace exercise](docs/trace.md).

## Team

| Contributor | Areas | Peer review |
| --- | --- | --- |
| Arsench1kk | Catalogue, shelf, account, API, storage, tests and release | Partner pending |

See [TEAM.md](TEAM.md) for ownership and submission status.

## Decisions

1. Use Open Library Search API for the catalogue and JSON Server for the local shelf. — Arsench1kk
2. Keep the catalogue query and selected search fields at the repository boundary. — Arsench1kk
3. Model the first matching edition separately from the work. — Arsench1kk
4. Use HTTPS by default and restrict debug cleartext to emulator loopback hosts. — Arsench1kk
5. Keep the Bearer value in secure storage and send it only to the configured shelf origin. — Arsench1kk
6. Cache the last valid catalogue response with its query in the Documents directory. — Arsench1kk
7. Update the shelf list using the object returned by POST or PUT and remove entries after a successful DELETE. — Arsench1kk
8. Run the entire defence session against deterministic fake repositories. — Arsench1kk
9. Keep one create/edit form and guard unsaved changes using PopScope. — Arsench1kk
10. Load the theme before building MaterialApp and subscribe the shelf badge to the count. — Arsench1kk

## Release

For a production server, provide an HTTPS base URL whose `/shelf` resource matches the Postman collection. For example, a service exposing `https://your-mock.example/api/v1/shelf` uses `SHELF_ORIGIN=https://your-mock.example/api/v1`. The committed production file contains the public catalogue host. A hosted shelf address is pending.

```sh
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=releases/1.0.1+2/symbols \
  --dart-define-from-file=env/prod.json \
  --dart-define=SHELF_ORIGIN=https://your-mock.example/api/v1
```

The app uses a demo session for class. The mock shelf is a shared educational dataset with no server-side account isolation. The signed defence APK uses `env/defence.json` to run offline. The builds use the existing course upload certificate. Signing properties belong in the ignored Android `key.properties`. Supply `storeFile`, `storePassword`, `keyAlias` and `keyPassword` for your own upload key.

### Pre-release checklist

- [x] Reverse-domain app ID and Flutter SDK defaults · `kz.arsench1kk.readingshelf` in [build.gradle.kts](android/app/build.gradle.kts).
- [x] Version and build configured · [pubspec.yaml](pubspec.yaml).
- [x] Signing files excluded · [.gitignore](.gitignore) and [Android ignores](android/.gitignore).
- [x] Release certificate verified against the APK · [public certificate](docs/upload-certificate.txt) and both APK signatures ([1.0.0](docs/signed-v1.0.0.txt), [1.0.1](docs/signed-v1.0.1.txt)).
- [ ] Upload key backed up off-device · no external destination available.
- [x] Production and defence presets present · [production](env/prod.json) and [defence](env/defence.json).
- [ ] Live CRUD over a hosted HTTPS endpoint · local CRUD covered by [Newman](docs/newman-run.txt).
- [x] About screen verified in a signed build · [Android 1.0.1 (2), release, defence](docs/about-release.png).
- [x] Environment constants centralized · [env.dart](lib/core/env.dart). No runtime host switch is exposed.
- [x] Custom adaptive icon, native splash and app name · [branding](assets/branding) and [main manifest](android/app/src/main/AndroidManifest.xml).
- [x] Split APK and symbols archived per version · local `releases/1.0.0+1/` and `releases/1.0.1+2/`. See [APK digests](docs/android-apk-sha256.txt).
- [x] Two GitHub Releases with attached ARM64 APKs · [lab02-v1.0.0](https://github.com/Arsench1kk/flutter/releases/tag/lab02-v1.0.0) and [lab02-v1.0.1](https://github.com/Arsench1kk/flutter/releases/tag/lab02-v1.0.1). See the [APK SHA-256 checksums](docs/android-apk-sha256.txt).
- [x] Static analysis, formatter, offline tests and layer check · results above.
- [ ] Install from release file on a physical Android phone over mobile data · Android hardware unavailable.
