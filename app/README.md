# STC Frontend

Flutter client for Sole-Trader Companion (STC), targeting **mobile
(Android + iOS), web, and desktop** from one codebase. Talks to
[`stc-backend-flask`](../stc-backend-flask) over its JSON API
(`docs/API.md` in that repo) and is **offline-first**: the app stays
fully usable without connectivity, edits queue locally in a Drift
(SQLite) database, and sync to the backend when back online, including
conflict detection when the same record was edited from two devices
while both were offline.

See [`docs/superpowers/specs/2026-07-10-flutter-frontend-design.md`](docs/superpowers/specs/2026-07-10-flutter-frontend-design.md)
for the full architecture (layering, sync engine, feature list).

## Prerequisites

- **Flutter SDK** (stable channel; Dart `^3.12.2` - see `pubspec.yaml`).
  Install via [flutter.dev](https://docs.flutter.dev/get-started/install)
  or a version manager (`fvm`).
- A running `stc-backend-flask` instance (see that repo's README) -
  defaults to `http://localhost:5000/api/v1`.
- Platform toolchains for whichever target you build:
  - **Android:** Android Studio + an SDK/emulator, or a physical device
    with USB debugging.
  - **iOS/macOS:** Xcode (macOS host only).
  - **Web:** nothing extra - Flutter ships Chrome-based tooling.
  - **Linux desktop:** `clang`, `cmake`, `ninja-build`, `pkgconf-pkg-config`,
    `gtk3-devel`, `libsecret-devel` (the last for
    `flutter_secure_storage`'s Linux backend). On Fedora:
    ```bash
    sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel libsecret-devel
    ```
    Debian/Ubuntu equivalents: `clang cmake ninja-build pkg-config libgtk-3-dev libsecret-1-dev`.
  - **Windows desktop:** Visual Studio with the "Desktop development with
    C++" workload (see `flutter doctor`).

Run `flutter doctor` after installing to confirm everything's wired up.

## Setup

```bash
flutter pub get
```

Drift's DAOs/schema (`lib/data/local/db/*.g.dart`) are generated
sources, checked in already - you only need to regenerate them after
editing a table or DAO:

```bash
dart run build_runner build --delete-conflicting-outputs
# or, while actively editing schema/DAOs:
dart run build_runner watch --delete-conflicting-outputs
```

## Running it

```bash
flutter devices          # list available targets (emulators, browsers, desktop)
flutter run               # run on the first available/connected device
flutter run -d chrome      # web
flutter run -d macos       # or linux / windows
```

By default the app points at `http://localhost:5000/api/v1` (see
`lib/data/remote/api_config.dart`). To point at a different backend
(a LAN host, staging, production), override at build/run time:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1
```

The same flag applies to `flutter build` for release builds.

## Building for release

```bash
flutter build apk               # Android
flutter build ios                # iOS (macOS host, needs signing setup)
flutter build web                 # Web
flutter build linux                # or macos / windows
```

Add `--dart-define=API_BASE_URL=...` to point the release build at a
real backend instead of localhost.

## Tests

```bash
flutter test                                          # everything
flutter test test/data/sync/sync_engine_test.dart      # one file
flutter analyze                                         # lint/static analysis
```

Test layout mirrors `lib/`: widget tests per feature screen, unit
tests for the sync engine (conflict detection, id remapping, outbox
draining, single-flight token refresh), and repository tests
(local-first read/write correctness).

## Project structure

```
lib/
  data/
    local/       # Drift schema, DAOs, secure token storage
    remote/      # dio API client, one file per backend blueprint
    repositories/ # local-first read/write + outbox queueing
    sync/        # sync engine, outbox draining, conflict handling
  domain/        # models (Item, etc.)
  features/      # one folder per screen (auth, items, databases, ...)
  app/           # router, theme, top-level DI wiring
```

UI never calls the API client directly - always through a repository,
which reads/writes Drift first (optimistic) and queues remote sync via
`sync_outbox`.

## Auth & offline behavior

Access/refresh tokens live in `flutter_secure_storage`. A `dio`
interceptor attaches `Authorization: Bearer <access_token>` and
handles single-flight token refresh on `401`. Logging out wipes the
entire local Drift database (no data bleed between accounts on a
shared device).

Local mutations apply instantly and queue in `sync_outbox`; a
background worker drains it whenever online. A `409 version_conflict`
pauses that op and surfaces it on the **Conflicts** screen for
manual (wholesale or field-by-field) resolution.
