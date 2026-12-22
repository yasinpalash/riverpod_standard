# Project Overview

## 1. What this is

A Flutter template/app demonstrating **Clean Architecture, feature-first**.
It talks to dummyjson.com: login, then a paginated/searchable product list.

Stack: Flutter · Riverpod 3 (`Notifier`) · Dio · Freezed + json_serializable ·
auto_route 11 · flutter_secure_storage · SharedPreferences (non-sensitive) ·
connectivity_plus · logger · mocktail (tests).

## 2. Architecture

### 2.1 Layers and dependency direction

```mermaid
flowchart LR
  subgraph Feature
    P[presentation<br/>screens, widgets, Notifiers]
    D[domain<br/>entities, repository contracts, use cases]
    DA[data<br/>models, data sources, repository impls]
    DI[di<br/>composition root]
  end
  C[core<br/>Either, Failure, UseCase, network, storage, theme]
  P --> D
  DA --> D
  DI --> DA
  DI --> D
  P -. reads providers .-> DI
  P --> C
  DA --> C
  D --> C
```

- Arrows mean "imports". **Domain depends on nothing but `core/typedefs`,
  `core/usecases`, `core/result` and `core/errors`.**
- `di/` is the composition root. Presentation may import `di/` only of its
  **own** feature to read providers.

### 2.2 Layer responsibilities

| Layer | Contains | Must NOT |
|---|---|---|
| `domain/entities` | Pure Dart immutable classes (Equatable) and business rules (e.g. `ProductListing.hasMore`) | know JSON, Flutter, Dio, storage |
| `domain/repositories` | Abstract contracts returning `ResultFuture<T>` | expose exceptions or DTOs |
| `domain/usecases` | One class per action, extends `UseCase<T, P>` | import data/presentation |
| `data/models` | Freezed + JSON DTOs with `toEntity()` / `fromEntity()` | leak into domain/presentation |
| `data/datasources` | Talk to API/storage, **throw** `AppException` | return `Either` or entities |
| `data/repositories` | Call data source inside `ExceptionMapper.guard`, map DTO → entity | contain UI logic |
| `presentation` | Screens, widgets, `Notifier`s, UI state | import `data/`, hold business rules, hold UI strings in state |
| `di` | Riverpod providers wiring data source → repository → use case | contain logic |

#### Project description

**Data**
The data layer is the outermost layer. It communicates with the server or local
storage and contains the repository implementations.

- **Data source**: describes how data is acquired and updated. A remote data
  source performs HTTP requests on the API; a local data source caches or
  persists data. Data sources throw `AppException` on failure.
- **Repository (implementation)**: the bridge between the data layer and the
  domain layer. It is the actual implementation of the domain repository
  contract and coordinates the data sources. It returns `Either<Failure, T>`.

**Domain**
The domain layer holds all the business logic. It is written in pure Dart,
without Flutter, because it should only care about business rules, not
implementation details.

- **Use cases**: the logic processing required by the app. One class per action.
  They communicate directly with the repository contracts.
- **Repositories (contracts)**: abstract classes that define the functionality
  expected from the outer layers.

**Presentation**
The presentation layer is the most framework-dependent layer. It handles the UI
and UI events and contains no business logic.

- **Widgets (screens/views)**: notify events and listen to the states emitted
  by the `Notifier`.
- **Providers (Notifiers)**: the logic processing required by the presentation.
  They communicate with the use cases from the domain layer.

**DI (`di/`)**
Wires data source → repository → use case. It is the only place a data
implementation is bound to a domain contract, so each layer can be swapped or
tested separately.

### 2.3 Folder map

**Project root (start here)**

```
riverpod_standard/
├── README.md            Start here: what the project is and how to run it.
├── CONTRIBUTING.md      How to contribute: branch, checks, PR rules.
├── Makefile             Shortcuts: make get / gen / dev / test / check / build-*. Run `make help`.
├── pubspec.yaml         Dependencies and app metadata (pubspec.lock pins exact versions).
├── analysis_options.yaml  Lint rules used by `flutter analyze` (same as CI).
├── l10n.yaml            Localization settings (where the .arb files are, what to generate).
├── dart_test.yaml       Test config: declares the `golden` tag (screenshot tests).
├── lib/                 All app source code (see below).
├── test/                All tests (see below).
├── docs/                Documentation: this overview, GUIDELINE, RULEBOOK, ARCHITECTURE_TARGET.
├── env/                 Per-flavor config JSON. Copy *.example.json to dev/staging/prod.json
│                        (real files are git-ignored, so secrets are never committed).
├── scripts/             Helper scripts: rename_project.dart (rename the template),
│                        gencov.sh (HTML coverage), check_coverage.sh (minimum coverage gate).
├── .github/             CI: workflows/ci.yml (format, analyze, tests, coverage) and the PR template.
├── .githooks/           pre-push hook: runs `make check` before every push (install: make hooks).
├── android/ ios/ web/   Platform projects generated by Flutter (native config, app ids, icons).
└── build/ coverage/     Generated output. Git-ignored; safe to delete.
```

**Inside `lib/`:** quick rule: **`core/` and `shared/` = reusable building blocks, `features/` =
one folder per screen-group of the app, `app/` + `config/` + `flavors/` = how the
app starts.** Dependencies point inward: presentation → domain ← data.

```
lib/
├── main.dart            Entry point. Runs the dev flavor by default.
├── flavors/             main_dev / main_staging / main_prod: one entry per environment.
├── config/              AppConfig (base URL, flags), per-environment values, config provider.
├── app/                 App shell: how the app boots and runs.
│   ├── app.dart            MaterialApp.router, theme, localization, session-expiry listener.
│   ├── bootstrap.dart      Startup: validate config, set system UI, create ProviderScope.
│   ├── global_error_handlers.dart  Catches uncaught errors and reports them.
│   ├── observers.dart      Riverpod / navigation observers (logging).
│   └── router/             auto_route routes (app_route.dart; .gr.dart is generated).
│
├── core/                Code with NO feature knowledge. Any feature may use it.
│   ├── auth/               TokenStore: where the access/refresh token is read and written.
│   ├── constants/          API paths, route names, storage keys (no magic strings).
│   ├── errors/             exceptions (data layer, thrown), failures (domain layer, returned),
│   │                       ExceptionMapper (exception -> failure), HTTP status mapper, error handler.
│   ├── result/             Either / Left / Right: a value that is a success or a failure.
│   ├── typedefs/           Short names: ResultFuture<T>, Result<T>, DataMap.
│   ├── usecases/           UseCase<T, P> base class and NoParams.
│   ├── network/            Dio ApiClient and ApiService, interceptors (auth, retry, connectivity,
│   │                       global error, redacted log), token refresher, network event bus.
│   ├── storage/            LocalStorageService (SharedPreferences, normal data),
│   │                       SecureStorageService (Keychain/Keystore, tokens and user).
│   ├── services/           Device helpers: connectivity, haptics, micro-interactions.
│   ├── theme/              Colors, spacing, motion, light/dark theme, component themes.
│   ├── widgets/            Generic UI pieces: AppButton, AppLoading, AppErrorView, AdaptiveScaffold.
│   ├── utils/              extensions, helpers, validators, responsive (phone/tablet/desktop).
│   ├── logging/            AppLogger and LogRedactor (hides secrets in logs).
│   ├── monitoring/         ErrorReporter hook (e.g. Crashlytics/Sentry).
│   └── system/             Status bar / system UI settings.
│
├── features/            One folder per feature. Each is self-contained.
│   ├── authentication/     Login.
│   ├── session/            Saved user: save, read, delete, "has session?".
│   ├── home/               Product list.
│   └── splash/             Start screen: decides Home or Login.
│        Inside a feature:
│        ├── data/          datasources (API/storage), models (JSON), repository implementations.
│        ├── domain/        entities (plain objects), repository contracts, use cases (business actions).
│        ├── presentation/  screens, widgets, providers (Notifier + state).
│        └── di/            Wires datasource -> repository -> use case (Riverpod providers).
│        (splash has only presentation: it reuses the session use cases.)
│
├── shared/              Used by several features, but app-specific (not generic like core).
│   ├── providers/          App-wide providers: network, storage, services, theme, monitoring.
│   └── widgets/            Internet status banner, 404 screen.
│
└── l10n/                Translations. Edit app_en.arb; the *_localizations files are generated.

test/
├── architecture/        Fails the build if a dependency, layout or theme rule is broken.
├── app/  core/  features/  shared/   Unit and widget tests, mirroring lib/.
├── goldens/             Reference screenshots for responsive golden tests (made on macOS).
├── scripts/             Tests for the project rename script.
├── support/             Shared fakes and test helpers.
└── flavor_config_test.dart, flutter_test_config.dart (golden tolerance)
```

Where do I put new code?

| I want to add... | Put it in |
|---|---|
| A new screen / flow | `features/<name>/` with data, domain, presentation, di |
| A new API call | feature `data/datasources` + `data/repositories`, expose via a `domain` use case |
| A reusable button or widget | `core/widgets` (generic) or `shared/widgets` (app-specific) |
| A new color, spacing or text style | `core/theme` |
| A new API path or storage key | `core/constants` |
| A new user-facing text | `l10n/app_en.arb` |

### 2.3.1 Automation: `.github/` and `.githooks/`

Two safety nets make sure broken code never reaches `master`. Both run the same
checks (`make check`), one on your machine and one on GitHub.

#### `.github/` (CI on GitHub)

| File | Purpose |
|---|---|
| `workflows/ci.yml` | **CI (Continuous Integration)**: a robot that runs on every pull request and every push to `master`. |
| `pull_request_template.md` | The form that pre-fills every new pull request with a checklist. |

What CI runs, on a clean Ubuntu machine:

1. `flutter pub get`
2. Code generation, then fail if generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`) are not committed
3. `dart format` check
4. `flutter analyze --fatal-infos` (lint and bugs)
5. `flutter test --coverage -x golden` (golden screenshot tests are skipped: they are rendered on macOS, so run them locally with `make check`)
6. Coverage minimum (55%)

Why it exists:
- Removes "works on my machine": everyone's code is verified on the same neutral machine.
- Broken code cannot be merged, and reviewers do not have to run checks by hand.
- The PR template reminds every author of the rules: `make check` passes, generated files committed, `make golden-update` after intentional UI changes, new text in `app_en.arb`, no secrets or real `env/*.json` committed.

How to set it up:
1. Nothing to install: it is already in the repo. Pushing to GitHub activates it.
2. To enforce it: GitHub, Settings, Branches, add a rule for `master`, enable
   "Require status checks to pass before merging" and select `verify`.

#### `.githooks/` (local guard before push)

| File | Purpose |
|---|---|
| `pre-push` | A shell script that Git runs automatically right before `git push`. |

It runs `make check` (format, analyze, tests, coverage). If anything fails, the push is cancelled.

Why it exists:
- You find mistakes in seconds on your machine instead of waiting minutes for CI.
- Fewer red CI runs, cleaner history.
- A safety net for new developers.

How to set it up:
1. Each developer runs once after cloning: `make hooks` (it runs `git config core.hooksPath .githooks`).
2. From then on every `git push` runs the check first.
3. Emergency bypass: `git push --no-verify` (CI will still check).

Note: Git does not activate hooks on clone, so every developer must run `make hooks` themselves.

#### How they work together

```mermaid
flowchart LR
  A[git push] --> B[".githooks/pre-push<br/>make check (local)"]
  B -->|pass| C[GitHub]
  C --> D[".github/workflows/ci.yml<br/>same checks, neutral machine"]
  D --> E["PR template checklist<br/>+ human review"]
  E --> F[merge]
```

### 2.4 Error model

```mermaid
flowchart LR
  API[Dio / storage] -->|throws DioException / AppException| DS[Data source]
  DS -->|throws| R[Repository impl<br/>ExceptionMapper.guard]
  R -->|Left Failure / Right entity| UC[Use case]
  UC --> N[Notifier]
  N -->|state| UI[Screen]
```

- `AppException` (core/errors/exceptions.dart): data-layer, thrown; carries a `FailureCode`.
- `Failure` (core/errors/failures.dart): domain-layer value, returned in `Left`;
  typed `code` + optional `serverMessage` (diagnostic only, never shown).
  `HttpStatusMapper` turns status numbers into codes. UI text comes from
  `failure.userMessage` (core/errors/failure_messages.dart).
- `ExceptionMapper.guard(() async => ...)` is the only place exceptions become
  failures.

## 3. Runtime flows

### 3.1 App start

```mermaid
sequenceDiagram
  participant M as main_*.dart
  participant B as bootstrap
  participant S as SplashScreen
  M->>B: bootstrap(config)
  B->>B: config.validate(), apply system UI
  B->>B: ProviderScope(overrides: appConfig, observers)
  B->>S: MyApp -> router initial route
  S->>S: HasSession use case
  S-->>S: logged in ? HomeRoute : LoginRoute
```

### 3.2 Session lifecycle (how the session is maintained)

| Step | What happens | Where |
|---|---|---|
| Login | `LoginParams` → `LoginUser` use case → `AuthenticationRepository.loginUser` → `POST /auth/login` → `AuthUserModel` → `User` entity | `features/authentication` |
| Start session | Same use case then calls `SessionRepository.saveUser`; user JSON (including `token`) is written to **secure storage** under `StorageKeys.user` | `features/session/data` |
| Every request | `AuthInterceptor` (the only place that sets the header) reads `access_token` or the `token` inside the stored user and sets `Authorization: Bearer …` | `core/network/interceptors/auth_interceptor.dart` |
| App relaunch | Splash runs `HasSession`; if a user exists go Home, else Login | `features/splash` |
| Current user | `currentUserProvider` (`GetCurrentUser`) feeds the drawer | `session/presentation` |
| Logout | `logoutProvider` → `DeleteSession` use case clears secure storage; router resets to Login | `HomeDrawer`, `session_provider.dart` |
| Expiry (HTTP 401) | For a request that carried a token, `GlobalErrorInterceptor` publishes `NetworkEventType.unauthorized` once on `NetworkEventBus`; `app.dart` listens, calls `logoutProvider`, `replaceAll([LoginRoute])`, shows a snackbar via `scaffoldMessengerKey` | `core/network`, `app/app.dart` |

```mermaid
sequenceDiagram
  participant UI as LoginScreen
  participant N as AuthNotifier
  participant U as LoginUser
  participant A as AuthRepository
  participant S as SessionRepository
  participant K as Secure storage
  UI->>N: login(username, password)
  N->>U: call(LoginParams)
  U->>A: loginUser
  A-->>U: Right(User) / Left(Failure)
  U->>S: saveUser(user)
  S->>K: write(user JSON)
  U-->>N: Right(User)
  N-->>UI: AuthState.success -> HomeRoute
```

### 3.2.1 Login — code walk-through (real code)

**1. Data source** throws on failure:
```dart
class LoginUserRemoteDataSource implements LoginUserDataSource {
  Future<AuthUserModel> loginUser({required String username, required String password}) async {
    final user = (await networkService.post(ApiConstants.authLogin,
      data: {'username': username, 'password': password},
      parser: (json) => AuthUserModel.fromJson(coerceJsonMap(json)))).getOrThrow();
    return user;
  }
}
```

**2. Repository impl** converts exceptions to `Failure` and DTO to entity:
```dart
ResultFuture<User> loginUser({required String username, required String password}) =>
    ExceptionMapper.guard(() async =>
        (await _dataSource.loginUser(username: username, password: password)).toEntity());
```

**3. Use case** holds the business step (authenticate, then save session):
```dart
class LoginUser extends UseCase<User, LoginParams> {
  ResultFuture<User> call(LoginParams params) async {
    final login = await _auth.loginUser(username: params.username, password: params.password);
    return login.fold(
      (failure) async => Left(failure),
      (user) async => (await _session.saveUser(user)).map((_) => user),
    );
  }
}
```

**4. DI** wires it (`features/authentication/di/auth_di.dart`):
```dart
final authRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => AuthenticationRepositoryImpl(ref.watch(authDataSourceProvider)));
final loginUserProvider = Provider(
  (ref) => LoginUser(ref.watch(authRepositoryProvider), ref.watch(sessionRepositoryProvider)));
```

**5. Notifier** calls the use case only and emits UI state:
```dart
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState.initial();

  Future<void> login(String username, String password) async {
    state = const AuthState.loading();
    final result = await ref.read(loginUserProvider)(
        LoginParams(username: username, password: password));
    state = result.fold(AuthState.failure, (_) => const AuthState.success());
  }
}
```

**6. Screen** watches `authStateNotifierProvider` and calls `login(...)` on tap.

Rules for the session: tokens live **only** in secure storage; never in
`SharedPreferences`, logs or state. Only the `session` feature reads/writes the
stored user; other features use `logoutProvider` / `currentUserProvider`.

### 3.3 Product list (pagination)

`HomeNotifier` keeps the current `ProductListing`. `FetchProducts` /
`SearchProducts` receive it, request `skip = listing.nextSkip`,
`limit = ProductListing.pageSize` and return the listing with the page
appended. When `hasMore` is false the use case does not call the repository and
the notifier emits `HomeConcreteState.endReached` (UI shows the snackbar text).

## 4. Cross-cutting concerns

| Concern | Implementation |
|---|---|
| Config / flavors | `AppConfig` (+ prod guard in `validate()`), entry points per flavor, optional `env/<flavor>.json` overrides |
| Networking | `ApiClient` (Dio) with Connectivity, Auth, Retry (idempotent only), GlobalError, Log interceptors |
| Connectivity | `ConnectivityService` → `connectivityStatusProvider` → `InternetStatusBanner` |
| Theme | `appThemeProvider` (`Notifier<ThemeMode>`), persisted in SharedPreferences |
| Logging / monitoring | `AppLogger`, `LogRedactor`; global error hooks send uncaught errors to the `ErrorReporter` given to `bootstrap` (default: redacted log) |
| Routing | auto_route 11, `RootStackRouter`, routes: Splash (initial), Login, Home |
| Codegen | Freezed, json_serializable, auto_route_generator via build_runner |

## 5. Known gaps / roadmap

See [ARCHITECTURE_TARGET §6](./ARCHITECTURE_TARGET.md). Note: Splash has no
domain/data layer by design (UI-only, calls `HasSession`).
