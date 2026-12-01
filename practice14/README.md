# Practice 14 — Users

Open the repository in IntelliJ IDEA and select **Practice 14** with an Android, iOS, or macOS target. Sign in with a sample email and a password of at least eight characters. The app uses a simulated sign-in. **Settings → About** shows the installed version, build mode, environment, API host and open-source licences.

## Run and build

Run from `practice14`:

```sh
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

For a staging check, run `flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid`. In debug builds **Settings → Developer: API host** overrides the host until cleared. Enter a hostname and optional port. The client uses HTTPS.

A release build requires a private Android upload key and an ignored `android/key.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. To produce split APKs and symbols, run:

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

See [NOTES.md](NOTES.md) for signing, environment checks, version history and symbolication.

## Pre-release checklist

- [x] App identity and SDK configuration · `kz.arsench1kk.users`, Flutter-provided min and target SDK.
- [x] Version and build number · APK metadata reports `1.0.1 (2)`.
- [x] Signing files ignored before generation · commit `f9d1d32`, clean key history check.
- [x] Release signed with the upload certificate · `apksigner verify --print-certs`.
- [ ] Off-device signing key backup · external destination unavailable.
- [x] Build environments · `env/local.json`, `env/prod.json`, and the staging run command.
- [x] Fake and staging runs · two demo users and the unavailable staging host verified on the iOS simulator.
- [x] About and licences · [release About screenshot](screenshot_about_release.png) and debug licence page check.
- [x] Debug host override · saved in preferences for debug builds, absent in release Settings.
- [x] App icon, splash, display name, and INTERNET permission · Android 12 launcher and APK manifest.
- [x] Split APK, matching symbols, and AAB · ARM64 archive in local `releases/1.0.1+2/` and production `app-release.aab`.
- [x] GitHub Release with verified APK · [v1.0.1](https://github.com/Arsench1kk/flutter/releases/tag/v1.0.1) and [release page screenshot](screenshot_release_page.png).
- [x] Quality checks and emulator smoke test · no analyzer issues, 12 passing tests, empty layer check, offline restart, camera denial and rotation.
- [ ] Install from the downloaded file on a physical Android phone over mobile data · tested on an Android 12 emulator.
