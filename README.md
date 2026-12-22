# neos_finance

Production-ready Flutter template: **feature-first Clean Architecture** with
Riverpod 3, Dio, Freezed, go_router and secure session storage.

Demo backend: [dummyjson.com](https://dummyjson.com) (login + product list/search).

## What's live today

| Area | Status |
|---|---|
| Splash → Home or Login by saved session | Live |
| Login (username/password), secure session storage | Live |
| Product list: pagination, search, pull to refresh | Live |
| Logout, light/dark/system theme | Live |
| 401 handling (single logout + snackbar), retry of idempotent requests | Live |
| Dev / staging / prod flavors (Android native) | Live |
| Token refresh, localization (en/bn), iOS native flavors | Not built (see [ARCHITECTURE_TARGET §6](docs/ARCHITECTURE_TARGET.md)) |

This is a foundation: add real product features by following the rulebook and guideline.

## Tech stack

| Package | Used for |
|---|---|
| `flutter_riverpod` 3 | State management (`Notifier`) and dependency injection |
| `freezed` / `json_serializable` | Immutable state classes and JSON DTOs (code generation) |
| `dio` | HTTP client with interceptors (auth, connectivity, redacted logs) |
| `go_router` + `go_router_builder` | Type-safe navigation (code generation) |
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
| [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) | Theme tokens ("Ledger"), how to use them, open design questions |
| [docs/Mobile-Handoff-ui.pdf](docs/Mobile-Handoff-ui.pdf) | UI handoff + BRD traceability (41 screens): the design source of truth |
| [docs/GUIDELINE.md](docs/GUIDELINE.md) | Conventions, how to add a feature, testing, Git, troubleshooting |
| [docs/ARCHITECTURE_TARGET.md](docs/ARCHITECTURE_TARGET.md) | Goals, invariants and their tests, workstreams, open decisions, project-level done |

## Quick start

Day-to-day work goes through the `Makefile`; it passes the right `--flavor`, `-t` entry point and
`--dart-define-from-file` together, so a flavor and its entry can't be mismatched.

1. Create env files once per clone (gitignored; copied from `env/*.example.json`):
   ```bash
   make env-init
   ```
   Then edit `env/<flavor>.json` (see [env/README.md](env/README.md)).
2. Run:
   ```bash
   make get     # dependencies
   make gen     # build_runner (Freezed, JSON, routes)
   make hooks   # optional: run `make check` before every git push
   make dev     # or: make staging / make prod
   ```

| Task | Command |
|---|---|
| Create env files | `make env-init` |
| Fetch dependencies | `make get` |
| Full clean + re-fetch | `make clean` |
| Codegen (once / watch) | `make gen` / `make watch` |
| Run dev / staging / prod | `make dev` / `make staging` / `make prod` |
| Release APK dev / staging | `make build-dev` / `make build-staging` |
| Release APK prod | `make build-apk` (cleans first, needs `env/prod.json`) |
| Release bundle prod | `make build-aab` (cleans first, needs `env/prod.json`) |
| Format, analyze, test | `make check` |
| Coverage report | `make cov` |
| Update golden images (intended UI change) | `make golden-update` |
| Regenerate app icon + native splash (after changing `AppLogoPainter`) | `make icons` |
| Pre-push hook | `make hooks` |
| List targets | `make help` |

A missing env file fails the target with a clear message; it never builds with the wrong config.

Without `make`, the equivalent commands (always pass both `--flavor` and `-t`):

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs

flutter run --flavor dev     -t lib/flavors/main_dev.dart     --dart-define-from-file=env/dev.json
flutter run --flavor staging -t lib/flavors/main_staging.dart --dart-define-from-file=env/staging.json
flutter run --flavor prod    -t lib/flavors/main_prod.dart    --dart-define-from-file=env/prod.json

flutter build apk       --release --flavor prod -t lib/flavors/main_prod.dart --dart-define-from-file=env/prod.json
flutter build appbundle --release --flavor prod -t lib/flavors/main_prod.dart --dart-define-from-file=env/prod.json

dart format --set-exit-if-changed . && flutter analyze --fatal-infos && flutter test
```

## Start a new project from this template

Rename the template once, right after cloning (or using it as a GitHub template). The script reads the
current name from the project, so it works on a fresh copy and on an already renamed one.

1. Start from a clean git tree (commit or stash first; the script refuses to run on uncommitted changes).
2. Preview, then apply:
   ```bash
   dart scripts/rename_project.dart --name shop_app --title "Shop App" --org com.acme --dry-run
   dart scripts/rename_project.dart --name shop_app --title "Shop App" --org com.acme
   ```
   Use plain `dart`, not `dart run` (the script has no package dependencies).
3. Rebuild and verify:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   make check
   ```
4. Review `git diff`, then finish by hand (the script does not touch these):
   - Real `BASE_URL` in `env/<flavor>.json` and a release signing config in `android/app/build.gradle.kts`.
   - Launcher icons, splash and any demo-backend code you do not need (dummyjson login and products).

| Flag | Meaning |
|---|---|
| `--name` | New Dart package name, `lower_snake_case` (e.g. `shop_app`) |
| `--title` | App display name (e.g. `"Shop App"`; Android gets `Shop App Dev` / `Shop App Staging`) |
| `--org` | Reverse-domain organisation (e.g. `com.acme`), used for the Android application id and iOS bundle id |
| `--dry-run` | Show what would change and write nothing |
| `--force` | Run even with uncommitted changes |

What it changes: the package name and every `package:` import, the Android application id, namespace and
`MainActivity` package folder, iOS bundle identifiers, app display names, and the bare name in `web/`, README,
Makefile, docs and tests. It lists anything that still mentions the old name so you can review it. iOS changes
are text only and have not been built in CI.

## App flow

```
main_<flavor>.dart
  -> bootstrap(AppConfig)
       BASE_URL override, validate(), global error handlers
  -> ProviderScope + App
       network-event listener (401 -> logout + snackbar)
  -> go_router
  -> Splash (restore saved session; the router guard then redirects)
  -> Home  or  Login
```

## Prerequisites

- Flutter stable 3.47+ (developed on 3.50.1 / Dart 3.14); the minimum is enforced in `pubspec.yaml`
- `make` (preinstalled on macOS; Windows: use Git Bash or WSL)
- Android and/or iOS toolchain
- Apple Silicon: Rosetta is needed for `flutter test` with this Flutter install
  (`softwareupdate --install-rosetta`)
- Always pass both `--flavor` and `-t` when calling `flutter` directly

## Architecture

### High-level layers

```text
┌─────────────────────────────────────────────────────────────┐
│ PRESENTATION                                                │
│   Screens / Widgets  →  Riverpod Notifiers (state)          │
└────────────────────────────┬────────────────────────────────┘
                             │ calls use cases only
┌────────────────────────────▼────────────────────────────────┐
│ DOMAIN  (pure Dart)                                         │
│   Entities · Use cases · Repository contracts · Failure     │
└────────────────────────────▲────────────────────────────────┘
                             │ implements contracts
┌────────────────────────────┴────────────────────────────────┐
│ DATA (per feature)                                          │
│   RepositoryImpl ─► ExceptionMapper.guard ─► Either         │
│      ├── Remote datasource (Dio, throws AppException)       │
│      └── Local datasource (secure / shared storage)         │
└───────────────┬─────────────────────────────┬───────────────┘
                │                             │
┌───────────────▼──────────────┐  ┌───────────▼───────────────┐
│ CORE · Network               │  │ CORE · Storage            │
│   ApiClient (Dio)            │  │   SecureStorageService    │
│   Connectivity, Auth, Retry, │  │   LocalStorageService     │
│   GlobalError, RedactedLog   │  │                           │
│   NetworkEventBus            │  │                           │
└───────────────┬──────────────┘  └───────────┬───────────────┘
                └──────────────┬──────────────┘
                               ▼
                  API (dummyjson)  /  device storage

di/ (per feature) is the only place that binds data impls to domain contracts.
```

### Error pipeline

```text
Dio / storage error
   │
   ▼  data source throws AppException (with HttpStatusMapper code)
Repository: ExceptionMapper.guard
   │
   ▼  Left(Failure + FailureCode)
UseCase ─► Notifier ─► UI shows l10n.failureMessage(failure) (chosen by code only)

401 on a token request ─► GlobalErrorInterceptor ─► NetworkEventBus
   ─► app.dart: logout once + snackbar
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

- `test/app/responsive_golden_test.dart` compares screens at phone/tablet/desktop sizes with
  `test/goldens/*.png` (0.5% tolerance for OS anti-aliasing). After an intended UI change run
  `make golden-update` and commit the images. CI uploads diffs as `golden-failures` on a mismatch.

```bash
flutter test
bash scripts/gencov.sh      # HTML coverage report (needs lcov: brew install lcov)
```

## Features

| Feature | What it does |
|---|---|
| `splash` | Shown while the saved session is read; the router guard then opens Home or Login |
| `authentication` | Login (username/password) and session start |
| `session` | Persists/reads/clears the logged-in user (secure storage) |
| `home` | Tab shell (Home, Inbox, My docs, Lookup, More), paginated product list + search, user + theme + logout in More |

## Environment config

Each flavor reads `env/<flavor>.json` (create with `make env-init`). Keys, git rules and
where the app name lives: [env/README.md](env/README.md).

## Flavors

Entry points: `lib/flavors/main_{dev,staging,prod}.dart`. Config lives in
`lib/config/app_config.dart` (base URL, timeouts, logging) and is validated at
startup. The `BASE_URL` override: [env/README.md](env/README.md).

Android has native flavors, so dev, staging and prod install side by side:

| Flavor | Entry | Launcher name | Application id |
|---|---|---|---|
| dev | `lib/flavors/main_dev.dart` | Neos Finance Dev | `com.neoscoder.neos_finance.dev` |
| staging | `lib/flavors/main_staging.dart` | Neos Finance Staging | `com.neoscoder.neos_finance.staging` |
| prod | `lib/flavors/main_prod.dart` | Neos Finance | `com.neoscoder.neos_finance` |

Prod rejects a non-https or placeholder `BASE_URL` at startup.

Android needs `--flavor` (the `make` targets pass it; in an IDE add
`--flavor dev` and `-t lib/flavors/main_dev.dart` to the run configuration).
iOS has no native flavors yet.

## Key paths

| Need | Path |
|---|---|
| Per-flavor config, timeouts, prod guard | `lib/config/app_config.dart` |
| Startup and error handlers | `lib/app/bootstrap.dart`, `lib/app/global_error_handlers.dart` |
| Routes (one file per feature) | `lib/features/<x>/presentation/routes/` |
| Router + auth guard | `lib/app/router/app_router.dart`, `auth_redirect.dart` |
| Dio client and interceptors | `lib/core/network/` |
| Error types and mapping | `lib/core/errors/` |
| User-facing text (all strings, failure messages) | `lib/l10n/app_en.arb`, `lib/l10n/l10n.dart` |
| Wiring data to domain | `lib/features/<feature>/di/` |
| Sample feature | `lib/features/home/` |

After changing Freezed, JSON or route files run `make gen`. Never hand-edit
`*.g.dart`, `*.freezed.dart`, `*.gr.dart`.

## Troubleshooting

| Problem | Fix |
|---|---|
| Wrong app name or id | Pass both `--flavor` and `-t` (or use `make`) |
| `env/<flavor>.json` missing | `make env-init` |
| Prod run throws at startup | Set a real https `BASE_URL` in `env/prod.json` |
| Generated file errors | `make gen` |
| Tests fail on Apple Silicon | Install Rosetta (see Prerequisites) |

More: [docs/GUIDELINE.md §11](docs/GUIDELINE.md).

## Contributing

1. Follow [docs/RULEBOOK.md](docs/RULEBOOK.md); `test/architecture` enforces it.
2. Notifiers call use cases only; repositories return `Either<Failure, T>`.
3. Keep PRs focused, no drive-by refactors.
4. Run `make check` (format, analyze, test) before review; `make hooks` does it on every push.
5. See [CONTRIBUTING.md](CONTRIBUTING.md) and the PR template.

## CI

`.github/workflows/ci.yml`: codegen freshness, format, `analyze --fatal-infos`,
tests with coverage.
