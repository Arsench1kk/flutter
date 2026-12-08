# Users — a Flutter REST client

Users is a mobile coursework app for browsing a user directory, keeping the last successful list available offline, and demonstrating a signed Android release.

| Users loaded from the API | Saved list during an offline start |
| --- | --- |
| <img src="practice15/docs/list.png" alt="Online users list" width="235"> | <img src="practice15/docs/offline.png" alt="Cached users list with an offline banner" width="235"> |

## Run it

```sh
cd practice14
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/prod.json
flutter test
```

Select an Android, iOS, or macOS target. The demo uses two local users. Sign in with `student@example.com` and a password of at least eight characters.

Try it on your Android phone using the signed ARM64 APK in [Users v1.0.1, build 2](https://github.com/Arsench1kk/flutter/releases/tag/v1.0.1).

## Architecture

- [`features/<name>/`](practice14/lib/features/) groups screens, ChangeNotifiers, and repositories by feature.
- [`core/api/`](practice14/lib/core/api/) builds HTTPS requests, limits the wait to ten seconds, and maps failures to sealed API exceptions.
- [The repository interface](practice14/lib/features/users/user_repository.dart) supports the HTTP implementation and a fake for tests and demo builds.
- [Settings](practice14/lib/features/settings/settings_model.dart), [the session](practice14/lib/core/storage/secure_store.dart), and [the cached list](practice14/lib/features/users/users_cache.dart) use preferences, secure storage, and a file respectively.
- [12 tests](practice14/test/) cover JSON models, repository and HTTP errors, and screen behavior.

## Team

| Area | Owner | Reviewer |
| --- | --- | --- |
| Users course project and release | [Arsen](https://github.com/Arsench1kk) | Peer review pending |

## Decisions

The Users project evolved from HTTP and JSON in Practice 11 to offline storage in Practice 12, repository interfaces in Practice 13, and the signed release in Practice 14. The interview materials use that released project as evidence. [Practice 14 verification](practice14/NOTES.md) · [Practice 15 materials](practice15/README.md)

## Course projects

Each numbered folder is a separate course project. Open the folder containing that practice's `pubspec.yaml` in IntelliJ IDEA, then run its `lib/main.dart`.

When the repository root is open in IntelliJ IDEA, select the matching shared run configuration (`Practice 02` through `Practice 14`) in the toolbar.

- [`practice02/`](practice02/) — Dart collections, models, catalogue and shelf states.
- [`practice03/`](practice03/) — profile screen and reusable widgets.
- [`practice04/`](practice04/) — interactive widgets and state.
- [`practice05/`](practice05/) — responsive, scrollable contacts layout.
- [`practice06/`](practice06/) — student list, detail, editing and navigation.
- [`practice07/`](practice07/) — validated sign-up form, keyboard focus, selection inputs and adaptive summary.
- [`practice08/`](practice08/) — Dart collections, reactive reading list, navigation results and validated add-book form.
- [`practice09/`](practice09/) — lifted cart state, ChangeNotifier, Provider subscriptions, selective rebuilds and widget-side effects.
- [`practice10/`](practice10/) — asynchronous loading states, FutureBuilder, streams, lifecycle cleanup and save errors.
- [`practice11/`](practice11/) — real HTTP requests, JSON models, typed API errors, and user creation.
- [`practice12/`](practice12/) — persistent settings, secure sessions, an offline cache, and profile photo permissions.
- [`practice13/`](practice13/) — feature-first organization, repository injection, and offline tests.
- [`practice14/`](practice14/) — Android signing, build environments, branding, and the Users release.
- [`practice15/`](practice15/) — interview answers, portfolio review, and three live-coding warm-ups.
- [`lab01/`](lab01/) — Campus Events app with models, adaptive event browser, registration, form validation, navigation and themes.
- [`lab02/`](lab02/) — Reading Shelf app with Open Library search, shelf CRUD and an offline defence mode.
