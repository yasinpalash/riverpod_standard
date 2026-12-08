# riverpod_standard

Production-ready Flutter template: **feature-first Clean Architecture** with
Riverpod 3, Dio, Freezed, auto_route and secure session storage.

Demo backend: [dummyjson.com](https://dummyjson.com) (login + product list/search).

## Tech stack

| Package | Used for |
|---|---|
| `flutter_riverpod` 3 | State management (`Notifier`) and dependency injection |
| `freezed` / `json_serializable` | Immutable state classes and JSON DTOs (code generation) |
| `dio` | HTTP client with interceptors (auth, connectivity, redacted logs) |
| `auto_route` | Type-safe navigation (code generation) |
| `flutter_secure_storage` | Session/token storage |
| `shared_preferences` | Non-sensitive local data |
| `connectivity_plus` | Offline banner and request guard |
| `equatable` | Value equality for entities |
| `logger` | Logging (secrets redacted) |
| `mocktail` / `http_mock_adapter` | Mocks for unit tests |

## Documentation (read in this order)

| Doc | Read it to learn |
|---|---|
| [docs/PROJECT_OVERVIEW.md](docs/PROJECT_OVERVIEW.md) | What the app does, architecture diagrams, folder map, request/session flows |
| [docs/RULEBOOK.md](docs/RULEBOOK.md) | The non-negotiable rules (enforced by tests/CI) |
| [docs/GUIDELINE.md](docs/GUIDELINE.md) | Conventions, how to add a feature, testing, Git, troubleshooting |
| [CLAUDE.md](CLAUDE.md) | Short brief for AI coding assistants |

## Quick start

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Freezed / JSON / routes
flutter run -t lib/flavors/main_dev.dart                   # or main_staging / main_prod
```

| Task | Command |
|---|---|
| All commands | `make help` |
| Local env overrides | `make env-init`, then edit `env/*.json` (`BASE_URL`, `APP_NAME`) |
| Analyze | `flutter analyze` |
| Format | `dart format lib test` |
| Test | `flutter test` |
| Coverage | `flutter test --coverage` |
| Regenerate code (watch) | `dart run build_runner watch --delete-conflicting-outputs` |

Requirements: Flutter stable 3.47+ (developed on 3.50.1), Dart ^3.7.2. On Apple Silicon, Rosetta is
needed for `flutter test` with this Flutter install
(`softwareupdate --install-rosetta`).

## Architecture at a glance

```
presentation ──► domain ◄── data          (di/ wires data → domain)
```

- `domain`: pure Dart (entities, repository contracts, use cases)
- `data`: DTOs, data sources (throw), repository impls (return `Either<Failure, T>`)
- `presentation`: screens + Riverpod `Notifier`s that call use cases only
- `core`: shared infrastructure; never imports features

Details and diagrams: [docs/PROJECT_OVERVIEW.md](docs/PROJECT_OVERVIEW.md).

## How a request flows

```
Screen ─► Notifier ─► UseCase ─► Repository (contract)
                                      ▲
                          RepositoryImpl ─► DataSource ─► API / storage
```

Data flows back as `Either<Failure, T>`; the Notifier maps it to UI state.

- Layer responsibilities (what each layer may and may not do):
  [docs/PROJECT_OVERVIEW.md §2.2](docs/PROJECT_OVERVIEW.md)
- Login, code level, step by step:
  [docs/PROJECT_OVERVIEW.md §3.2](docs/PROJECT_OVERVIEW.md)
- Build a new feature: [docs/GUIDELINE.md §5](docs/GUIDELINE.md)

## Project structure

```
lib/
├── app/           MaterialApp.router, bootstrap, observers
├── config/        AppConfig per flavor (dev / staging / prod)
├── core/          Either, Failure, UseCase, network, storage, theme, shared widgets
├── flavors/       main_dev / main_staging / main_prod entry points
├── shared/        app-wide providers (network, storage)
└── features/
    └── <feature>/
        ├── data/          datasources, models, repositories
        ├── domain/        entities, repositories (contracts), usecases
        ├── presentation/  providers (Notifiers + state), screens, widgets
        └── di/            Riverpod wiring
test/                      mirrors lib/ + test/architecture (dependency rules)
```

## Testing

- `test/` mirrors `lib/`; `mocktail` mocks dependencies; no real network or storage.
- `test/architecture` enforces the layer rules; do not edit it to make a build pass.
- Examples and patterns: [docs/GUIDELINE.md §8](docs/GUIDELINE.md).

```bash
flutter test
bash scripts/gencov.sh      # HTML coverage report (needs lcov: brew install lcov)
```

## Features

| Feature | What it does |
|---|---|
| `splash` | Checks for a saved session, routes to Home or Login |
| `authentication` | Login (username/password) and session start |
| `session` | Persists/reads/clears the logged-in user (secure storage) |
| `home` | Paginated product list, search, drawer with user + logout |

## Flavors

Entry points: `lib/flavors/main_{dev,staging,prod}.dart`. Config lives in
`lib/config/app_config.dart` (base URL, timeouts, logging) and is validated at
startup.

## CI

`.github/workflows/ci.yml`: codegen freshness, format, `analyze --fatal-infos`,
tests with coverage.
