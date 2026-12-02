# Team

The working project records one contributor, Arsench1kk. Pair membership and the reviewing GitHub account are pending confirmation.

## Owners

| Area | Owner | Reviewer |
| --- | --- | --- |
| `lib/features/catalogue/` and `test/features/catalogue/` | Arsench1kk | Pending |
| `lib/features/shelf/` and `test/features/shelf/` | Arsench1kk | Pending |
| `lib/features/account/auth/` and its tests | Arsench1kk | Pending |
| `lib/features/account/settings/` and its tests | Arsench1kk | Pending |
| `lib/core/api/` and its tests | Arsench1kk | Pending |
| `lib/core/storage/` and storage tests | Arsench1kk | Pending |
| `lib/core/ui/`, `lib/core/env.dart` and `lib/main.dart` | Arsench1kk | Pending |
| `mock/`, `tool/`, `docs/`, platform packaging and release | Arsench1kk | Pending |

## Workflow

Use a `feature/<name>` branch and open a pull request to `main`. For a pair submission, the reviewer runs the tests and records a change they requested in the PR before approving. Merge after review. If working as an approved individual, record the instructor's expectations for reviewing the work.

## Contributions

Record the results of `git shortlog -sn --all` on defence day. At present there is one contributor. The two-contributor balance and peer review are pending for a pair submission.

## Decisions

- Open Library Search API at `https://openlibrary.org/search.json` supplies the catalogue and nested editions. — Arsench1kk
- JSON Server at `http://127.0.0.1:3000/shelf` supplies the local CRUD resource. Android uses `http://10.0.2.2:3000/shelf`. A hosted HTTPS base URL is pending. — Arsench1kk
- Sessions, preferences and user files use secure storage, preferences and Documents respectively. — Arsench1kk
- A successful catalogue response is cached in Documents and reused for the same query on a connection failure. — Arsench1kk
- The app can be defended offline with both fake repositories. — Arsench1kk
- Shelf changes use the response body or status returned by the CRUD API. — Arsench1kk
