# Practice 14 notes

## Identity and versions

The application ID and namespace are `kz.arsench1kk.users`. Android uses the ID and signing certificate to identify compatible updates. With `1.0.0+1`, people see the version name `1.0.0` and the store uses build number `1` as the version code. Increase the build number on every Play upload. Gradle reads both values from Flutter and keeps the same version code across the three APK splits. The project was bumped to `1.0.1+2`.

The initial macOS debug package reported version `1.0.0` and build `1`. After the bump, the iOS Simulator About screen reported `1.0.1 (2)` in both local and staging debug runs. Installed package metadata is read by `package_info_plus`. Hot restart refreshes Dart state, while changes to installed Android version metadata require an APK rebuild and reinstall.

## Signing and recovery

Rules for ignoring the keystore, `android/key.properties` and local environment files were committed before generating the key. The RSA-2048 signing key uses the alias `upload`. The key and its password stay on this Mac. An off-device backup is pending because an external destination was unavailable.

Someone with the private signing key and its password could sign an APK with the same application ID. Devices with a compatible install could accept it as an update if its version code permits the update. Play App Signing separates the upload key used to authenticate submissions from the app signing key Google uses for APKs distributed through Play. A compromised Play upload key can be reset through Play Console. [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)

For a signing file that was accidentally committed, first treat the key as exposed and coordinate credential rotation. The history commands are `git filter-repo --path path/to/file --invert-paths` and a coordinated `git push --force-with-lease --all` after configuring the remote. Affected tags and existing copies need separate cleanup.

## Build environments

`Env` reads compile-time inputs. `USE_FAKES=true` selects an in-memory repository with two users. The local and production JSON files contain public settings. Staging was tested with `ENV=staging` and `API_HOST=example.invalid` on the iOS simulator. The list showed **No connection** and About displayed both injected values. The fake build showed both sample users and the **Offline demo** label.

The debug-only host picker saves a runtime preference and recreates the users model with this host. A compile-time `fromEnvironment` constant cannot observe a value written to preferences. Release builds skip that preference and omit the developer tile so the baked-in host is the one used for requests.

## Release symbols

Without the matching symbols, a release crash trace can contain shortened names or program-counter addresses. Use the symbols from the exact build and ABI:

```sh
flutter symbolize -i crash.txt -d 'releases/1.0.1+2/symbols/app.android-arm64.symbols'
```

Use the APK for direct installation and the AAB when uploading to Play. `releases/` is ignored so the APK and symbols can be archived together locally.

## Android build and verification

The Android implementation bundled with permission_handler 13 requires `android-37`. Flutter's Gradle toolchain could locate the available SDK package only as `android-37.0`. Practice 14 keeps Flutter's Android SDK defaults by using permission_handler 12.0.3, which resolves the Android implementation 13.0.1. [Android implementation changelog](https://pub.dev/packages/permission_handler_android/changelog#1400)

The three signed APKs target ARM32, ARM64, and x86-64. The ARM64 package reports `kz.arsench1kk.users`, `versionName=1.0.1`, `versionCode=2`, the label **Users**, and the main manifest's INTERNET permission. The production AAB built separately.

| Build | Bytes | Approximate size |
| --- | ---: | ---: |
| Obfuscated ARM64 release APK | 18,086,421 | 18.1 MB |
| Universal debug APK | 162,990,233 | 163.0 MB |
| Production AAB | 52,544,214 | 52.5 MB |

The debug APK contains multiple architectures. Its size difference also reflects debug versus release compilation.

The APK uses Android Signature Scheme v2. `keytool -printcert -jarfile` reports `Not a signed jar file` because it looks for a JAR signature. `apksigner verify --print-certs` verified the APK and reported the same SHA-256 fingerprint as `keytool -printcert -file` on the upload certificate.

```text
Owner: CN=Users Android Upload, O=Arsench1kk, C=KZ
Issuer: CN=Users Android Upload, O=Arsench1kk, C=KZ
SHA256: CE:05:65:BC:76:99:78:6A:2B:F1:B5:21:20:6D:35:C6:62:33:E3:E9:CE:8F:4D:55:B3:9E:3C:E9:0D:74:15:42
Subject Public Key Algorithm: 2048-bit RSA key
```

I installed the archived APK from its file on an Android 12 ARM64 emulator. It loaded users from JSONPlaceholder, restored the saved list with its banner on a cold start in airplane mode, and stayed usable after denying camera access and rotating the screen. The production [About screenshot](screenshot_about_release.png) shows `1.0.1 (2)`, `release`, `prod` and the expected API host. The debug host picker was absent from the release Settings screen. A physical Android phone and mobile data were unavailable.

The Android 12 launcher showed the **Users** name and icon. A cold launch by tapping that icon showed the generated splash mark on its indigo background.

For the version control experiment, I hard-coded `versionCode = 1` and asked Flutter for build number `3`. The debug APK still reported `versionCode=1`. I restored `flutter.versionCode`, and the production files use build `2`.

For the network control experiment, I built a separate release APK with the main manifest's INTERNET permission removed and omitted the production define file. On a clean emulator install it showed **No connection** on the list and `local` in About, while retaining the default public hostname. I restored the manifest and reinstalled the archived production APK. Its permission and production environment were both verified before the experiment.

The public [GitHub Release](https://github.com/Arsench1kk/flutter/releases/tag/v1.0.1) lists the ARM64 APK. GitHub reports the same SHA-256 as the archived local file, `32ac82f9594afaef0cacabf82df4fe02a23622c47d00c67cfff42fdebfa385c5`.
