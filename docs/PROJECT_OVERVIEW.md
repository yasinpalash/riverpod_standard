# Project Overview

## 1. What this is

A Flutter template/app demonstrating **Clean Architecture, feature-first**.
It talks to dummyjson.com: login, then a paginated/searchable product list.

Stack: Flutter · Riverpod 3 (`Notifier`) · Dio · Freezed + json_serializable ·
go_router 18 · flutter_secure_storage · SharedPreferences (non-sensitive) ·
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
│   └── router/             GoRouter provider (app_router.dart) and the pure route guard (auth_redirect.dart). Route classes live in each feature.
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
│   └── splash/             Start screen: shown while the saved session is read.
│        Inside a feature:
│        ├── data/          datasources (API/storage), models (JSON), repository implementations.
│        ├── domain/        entities (plain objects), repository contracts, use cases (business actions).
│        ├── presentation/  screens, widgets, providers (Notifier + state).
│        └── di/            Wires datasource -> repository -> use case (Riverpod providers).
│        ├── presentation/routes/  the feature's @TypedGoRoute class (*_route.dart; *.g.dart is generated).
│        (splash has only presentation: no data or domain.)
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
  `context.l10n.failureMessage(failure)` (lib/l10n).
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
  S->>S: sessionStatusProvider reads HasSession (status: unknown)
  S-->>S: router guard authRedirect: authenticated -> Home, else -> Login
```

### 3.2 Session lifecycle (how the session is maintained)

| Step | What happens | Where |
|---|---|---|
| Login | `LoginParams` → `LoginUser` use case → `AuthenticationRepository.loginUser` → `POST /auth/login` → `AuthUserModel` → `User` entity | `features/authentication` |
| Start session | Same use case then calls `SessionRepository.saveUser`; user JSON (including `token`) is written to **secure storage** under `StorageKeys.user` | `features/session/data` |
| Every request | `AuthInterceptor` (the only place that sets the header) reads `access_token` or the `token` inside the stored user and sets `Authorization: Bearer …` | `core/network/interceptors/auth_interceptor.dart` |
| App relaunch | `sessionStatusProvider` runs `HasSession` (status `unknown`, splash shows); the router guard then redirects to Home or Login | `session_status_provider.dart`, `app/router/auth_redirect.dart` |
| Current user | `currentUserProvider` (`GetCurrentUser`) feeds the drawer | `session/presentation` |
| Logout | `logoutProvider` → `DeleteSession` clears secure storage → `signedOut()`; the router guard redirects to Login | `HomeDrawer`, `session_provider.dart` |
| Expiry (HTTP 401) | For a request that carried a token, `GlobalErrorInterceptor` publishes `NetworkEventType.unauthorized` once on `NetworkEventBus`; `app.dart` listens, calls `logoutProvider` (the guard redirects to Login), shows a snackbar via `scaffoldMessengerKey` | `core/network`, `app/app.dart` |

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
  N-->>UI: AuthState.success + signedIn() -> router guard opens Home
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

### 3.4 Network call, end to end (screen to API and back)

Worked example: the Home screen loads the first page of products
(`GET https://dummyjson.com/products?skip=0&limit=20`). Every API call in the
app follows the same path; only the feature files change.

#### 3.4.1 The big picture

```mermaid
flowchart TB
  subgraph PRES["presentation (UI + state)"]
    S["home_screen.dart<br/>watches state, shows list"]
    N["home_notifier.dart<br/>HomeNotifier: loading/loaded/failure"]
  end
  subgraph DOM["domain (pure Dart, no Flutter, no Dio)"]
    UC["product_usecases.dart<br/>FetchProducts"]
    RC["home_repository.dart<br/>abstract HomeRepository"]
    EN["product_page.dart / product_listing.dart<br/>entities"]
  end
  subgraph DATA["data (talks to the outside world)"]
    RI["home_repository_impl.dart<br/>ExceptionMapper.guard"]
    DS["home_remote_data_source.dart<br/>path + query + parser"]
    MD["product_model.dart<br/>JSON to model to entity"]
  end
  subgraph CORE["core/network (shared by ALL features)"]
    AS["api_service.dart<br/>abstract get/post/put/..."]
    AC["api_client.dart<br/>ApiClient (Dio + interceptors)"]
    IN["interceptors/*"]
    EH["error_handler.dart + api_response_parser.dart"]
  end
  NET(("Internet<br/>dummyjson.com"))

  S -->|"1 ref.read(...).fetchProducts()"| N
  N -->|"2 ref.read(fetchProductsProvider)(listing)"| UC
  UC -->|"3 repository.fetchProducts(skip, limit)"| RC
  RC -.implemented by.-> RI
  RI -->|"4 datasource.fetchPaginatedProducts"| DS
  DS -->|"5 networkService.get(path, query, parser)"| AS
  AS -.implemented by.-> AC
  AC -->|"6 dio.request"| IN
  IN -->|"7 HTTP"| NET
  NET -->|"8 JSON"| IN
  IN --> EH
  EH -->|"9 Right(model) or Left(AppException)"| DS
  DS -->|"10 getOrThrow()"| RI
  RI -->|"11 Right(entity) or Left(Failure)"| UC
  UC -->|"12 Result"| N
  N -->|"13 state = ..."| S
  MD -.used by.-> DS
  EN -.returned as.-> RC
```

Rule of thumb: **arrows go down on the way out, and the answer climbs back up
the same files, each layer translating the data into its own type.**

| Layer | Type it speaks | Knows about |
|---|---|---|
| Screen / Notifier | `HomeState` | use cases only |
| Use case / Repository contract | `Either<Failure, Entity>` | nothing outside Dart |
| Repository impl / Datasource | models (JSON), `AppException` | Dio via `ApiService` |
| `ApiClient` + interceptors | raw HTTP, `DioException` | Dio |

#### 3.4.2 Sequence (what happens in time)

```mermaid
sequenceDiagram
  autonumber
  participant UI as HomeScreen
  participant N as HomeNotifier
  participant UC as FetchProducts
  participant R as HomeRepositoryImpl
  participant D as HomeRemoteDatasource
  participant A as ApiClient (Dio)
  participant I as Interceptors
  participant S as dummyjson.com

  UI->>N: build() schedules fetchProducts()
  N->>N: state = loading
  N->>UC: call(ProductListing()) (empty list)
  UC->>R: fetchProducts(skip: 0, limit: 20)
  R->>D: ExceptionMapper.guard(...) then fetchPaginatedProducts
  D->>A: get('/products', {skip:0, limit:20}, parser)
  A->>I: request goes through the chain
  I->>S: GET /products?skip=0&limit=20 (+ Bearer token)
  S-->>I: 200 {products:[...], total:194, skip:0}
  I-->>A: Response
  A->>A: parser(json) to ProductPageModel
  A-->>D: Right(ProductPageModel)
  D-->>R: page (getOrThrow)
  R-->>UC: Right(ProductPage entity)
  UC-->>N: Right(listing with page appended)
  N->>N: state = loaded(productList)
  N-->>UI: Riverpod rebuilds the widget
```

#### 3.4.3 File by file (with the real code)

Read them in this order. Each block is the actual code, trimmed.

**Step 1. Screen starts the call.** `features/home/presentation/screens/home_screen.dart`
The screen never calls an API. It *watches* state and tells the notifier
what the user did.

```dart
final state = ref.watch(homeNotifierProvider);        // rebuilds on every change

void scrollControllerListener() {                      // user scrolled to the bottom
  if (scrollController.position.maxScrollExtent == scrollController.offset) {
    ref.read(homeNotifierProvider.notifier).fetchProducts(); // ask for next page
  }
}
// body: loading -> AppLoading, data -> list/grid, failure -> error view + retry
```

**Step 2. Notifier holds the state.** `features/home/presentation/providers/state/home_notifier.dart`
Runs the use case, turns the result into a `HomeState`.

```dart
@override
HomeState build() {
  Future.microtask(fetchProducts);        // first load starts automatically
  return const HomeState.initial();
}

Future<void> _load(ResultFuture<ProductListing> Function(ProductListing) load) async {
  if (_isBusy) return;                    // ignore double triggers
  state = state.copyWith(state: HomeConcreteState.loading, isLoading: true);
  final result = await load(_listing);    // <-- calls the use case
  if (generation != _generation) return;  // ignore stale answers (search changed)
  result.fold(
    (failure) => state = state.copyWith(state: HomeConcreteState.failure, failure: failure),
    (listing) => state = state.copyWith(productList: listing.products, state: HomeConcreteState.loaded),
  );
}
```
State shape: `home_state.dart` (`HomeConcreteState`: initial, loading, loaded,
failure, fetchingMore, fetchedAllProducts, endReached).
Provider: `home_state_provider.dart` (`homeNotifierProvider`).

**Step 3. Use case holds the business rule.** `features/home/domain/usecases/product_usecases.dart`

```dart
class FetchProducts extends UseCase<ProductListing, ProductListing> {
  const FetchProducts(this._repository);
  final HomeRepository _repository;

  @override
  ResultFuture<ProductListing> call(ProductListing params) async {
    if (!params.hasMore) return Right(params);          // nothing left: no network call
    final result = await _repository.fetchProducts(
      skip: params.nextSkip,                            // already loaded count
      limit: ProductListing.pageSize,                   // 20
    );
    return result.map(params.append);                   // add new page to the list
  }
}
```

**Step 4. Repository contract.** `features/home/domain/repositories/home_repository.dart`
Only an interface, so domain never imports Dio. Tests replace it with a fake.

```dart
abstract class HomeRepository {
  ResultFuture<ProductPage> fetchProducts({required int skip, required int limit});
}
```

**Step 5. Repository implementation turns exceptions into failures.**
`features/home/data/repositories/home_repository_impl.dart`

```dart
ResultFuture<ProductPage> fetchProducts({required int skip, required int limit}) =>
    ExceptionMapper.guard(() async {                    // try/catch lives in ONE place
      final page = await _datasource.fetchPaginatedProducts(skip: skip, limit: limit);
      return page.toEntity();                           // model -> entity
    });
```
`core/errors/exception_mapper.dart`: `guard` returns `Right(value)` or
`Left(Failure)` (maps `AppException` to `Failure` with a `FailureCode`).

**Step 6. Datasource knows the URL.** `features/home/data/datasources/home_remote_data_source.dart`
The only file that knows the endpoint path and query names.

```dart
static const _productsPath = '/products';

Future<ProductPageModel> fetchPaginatedProducts({required int skip, required int limit}) async {
  final result = await networkService.get<ProductPageModel>(
    _productsPath,
    queryParameters: {'skip': skip, 'limit': limit},
    parser: _parse,                                     // how to read the JSON
  );
  return result.getOrThrow();                           // Left -> throws AppException
}

ProductPageModel _parse(dynamic json) => ProductPageModel.fromJson(coerceJsonMap(json));
```

**Step 7. Model reads JSON.** `features/home/data/models/product_model.dart`
(`.freezed.dart` / `.g.dart` are generated by `make gen`, never edit).

```dart
factory ProductPageModel.fromJson(Map<String, dynamic> json) => _$ProductPageModelFromJson(json);
ProductPage toEntity() => ProductPage(products: products.map((p) => p.toEntity()).toList(), total: total, skip: skip);
```
Fields have defaults (`@Default('')`, `_toInt`, `_toDouble`), so a missing or
wrongly typed JSON field does not crash the app.

**Step 8. `ApiService`, the shared gateway.** `core/network/api_service.dart`
Abstract: `get / post / put / patch / delete / upload / download`, each returns
`Either<AppException, T>`. Features depend on this, never on Dio.
It is created once in `shared/providers/network_providers.dart`
(`apiServiceProvider`) with the base URL from `AppConfig` (`env/<flavor>.json`,
`BASE_URL`).

**Step 9. `ApiClient`, the Dio implementation.** `core/network/api_client.dart`

```dart
Future<Either<AppException, T>> get<T>(String endpoint, {queryParameters, required parser, ...})
    => _request('GET', endpoint, queryParameters: queryParameters, parser: parser, ...);

// _request -> handleException(() => dio.request(...), parser: parser)
```
Its constructor registers the interceptors, **in this order** (order matters):

```dart
dio.interceptors.addAll([
  ConnectivityInterceptor(...),   // 1
  AuthInterceptor(...),           // 2
  RetryInterceptor(...),          // 3
  GlobalErrorInterceptor(...),    // 4
  if (enableLogging) RedactedLogInterceptor(),  // 5
]);
```

**Step 10. Interceptors, the toll gates.** `core/network/interceptors/`

| # | File | On the way out (request) | On the way back (error) |
|---|---|---|---|
| 1 | `connectivity_interceptor.dart` | No internet? Reject at once with `NoInternetException` (no request sent) | n/a |
| 2 | `auth_interceptor.dart` | Adds `Authorization: Bearer <token>` from `TokenStore` | On **401** with a token: `TokenRefresher` (`token_refresher.dart`, `POST /auth/refresh`, one refresh at a time) then repeats the request once |
| 3 | `retry_interceptor.dart` | n/a | Retries **idempotent** requests (GET, PUT, DELETE, ...) on timeout / 502 / 503 / 504, max 2 times, exponential backoff + jitter. Never retries POST |
| 4 | `global_error_interceptor.dart` | n/a | Reports the error (`ErrorReporter`), publishes `NetworkEvent` on `NetworkEventBus`: 401 -> `unauthorized` (app logs the user out), 5xx -> `serverError` |
| 5 | `redacted_log_interceptor.dart` | Logs request/response with secrets hidden (`LogRedactor`) | Logs the error |

Per-request switches live in `core/network/request_extras.dart`
(`disableRetry`, `deferErrorHandling`, `authRetried`) so the interceptors do
not loop on each other.

**Step 11. Response to result.** `core/errors/error_handler.dart` +
`core/network/api_response_parser.dart`

```dart
try {
  final res = await handler();                       // dio.request(...)
  return Right(ApiResponseParser.parse(res, parser: parser));   // JSON -> model
} catch (e) {
  return Left(_toException(e, endpoint));            // DioException -> AppException(code)
}
```
`_toException` maps timeout -> `FailureCode.timeout`, no network ->
`noConnection`, HTTP status -> `HttpStatusMapper` (`core/errors/http_status_mapper.dart`)
-> `unauthorized / notFound / server ...`.
If the API wraps data as `{success, message, data}` pass `unwrapEnvelope: true`.

**Step 12. Back up the stack.** The datasource `getOrThrow()`s, the repository
`guard` turns the throw into `Left(Failure)`, the use case passes it on, the
notifier `fold`s it into `HomeState`, and the screen rebuilds.
The user sees localized text from `context.l10n.failureMessage(failure)`
(`lib/l10n`), chosen by `FailureCode`, never the raw server message.

#### 3.4.4 The three outcomes

```mermaid
flowchart LR
  R[Request] --> C{Result}
  C -->|200 OK| OK["Right(entity)<br/>state = loaded<br/>list shown"]
  C -->|"timeout / 502-504"| RT["RetryInterceptor<br/>retry up to 2x"] --> C2{Still failing?}
  C2 -->|no| OK
  C2 -->|yes| F
  C -->|"401 + token"| RF["refresh token, repeat once"] --> C3{Worked?}
  C3 -->|yes| OK
  C3 -->|no| LO["unauthorized event<br/>auto logout to Login"]
  C -->|"no internet / 404 / 5xx"| F["Left(Failure(code))<br/>state = failure<br/>error view or snackbar"]
```

#### 3.4.5 Where the real server answers differ

| Server returns | `FailureCode` | What the user sees |
|---|---|---|
| 200 + JSON | (success) | the list |
| no internet | `noConnection` | error view, retry |
| timeout | `timeout` | error view, retry (after 2 auto retries) |
| 401 (token expired) | `unauthorized` | silent refresh, else back to Login |
| 404 | `notFound` | error view |
| 500+ | `server` | error view (event published) |
| unexpected exception | `unknown` | generic error |

#### 3.4.6 How to add your own API call (recipe)

Example: `GET /products/{id}` (product detail). Touch these files, in order:

1. **Model** `data/models/product_model.dart`: reuse `ProductModel` (run `make gen` if you add fields).
2. **Datasource** `data/datasources/home_remote_data_source.dart`: add
   `Future<ProductModel> fetchProduct(int id)` that calls
   `networkService.get('/products/$id', parser: (j) => ProductModel.fromJson(coerceJsonMap(j)))` then `.getOrThrow()`.
3. **Repository contract** `domain/repositories/home_repository.dart`:
   `ResultFuture<Product> fetchProduct(int id);`
4. **Repository impl** `data/repositories/home_repository_impl.dart`:
   `ExceptionMapper.guard(() async => (await _datasource.fetchProduct(id)).toEntity())`.
5. **Use case** `domain/usecases/product_usecases.dart`: `class GetProduct extends UseCase<Product, int>` calling the repository.
6. **DI** `di/home_di.dart`: `final getProductProvider = Provider((ref) => GetProduct(ref.watch(homeRepositoryProvider)));`
7. **Notifier / provider** `presentation/providers/`: call `ref.read(getProductProvider)(id)` and `fold` into state.
8. **Screen**: `ref.watch` the state and render loading / data / error.
9. **Test**: fake the repository (see `test/features/home`), then `make check`.

Never skip a layer. `domain` and `presentation` must not import Dio or
`core/network`: `test/architecture` fails the build if they do.

### 3.5 Navigation and the route guard

Routing is `go_router` with typed routes. Screens never decide where to go
after login or logout: they only change the **session**, and the router guard
redirects.

```mermaid
flowchart LR
  L[Login success] -->|"signedIn()"| SS
  O[Logout button] -->|"logoutProvider -> signedOut()"| SS
  E["HTTP 401 (token expired)"] -->|"app.dart -> logoutProvider"| O
  SS["sessionStatusProvider<br/>unknown / authenticated / unauthenticated"] -->|"refreshListenable"| G["GoRouter redirect<br/>authRedirect()"]
  G --> R{"where?"}
  R -->|authenticated| H[Home]
  R -->|unauthenticated| LG[Login]
  R -->|unknown| SP[Splash]
```

| Session status | on splash | on login | any other path |
|---|---|---|---|
| `unknown` (app starting) | stay | splash | splash |
| `authenticated` | home | home | stay |
| `unauthenticated` | login | stay | login |

Files:
- `features/session/presentation/providers/session_status_provider.dart`: the status; reads `HasSession` once at start.
- `app/router/auth_redirect.dart`: the guard, a pure function (unit-tested).
- `app/router/app_router.dart`: `GoRouter`, `appRoutes`, `appRouterProvider`.
- `features/<x>/presentation/routes/*_route.dart`: each feature's own `@TypedGoRoute` class.
- `shared/widgets/not_found_screen.dart`: shown for a path no route matches.

Behaviour worth knowing:
- A deep link to `/home` while signed out lands on Login; while the session is still `unknown` it waits on Splash.
- An unknown path shows NotFound only for a signed-in user; a signed-out user is sent to Login.
- To open another screen from code use the typed route: `const HomeRoute().go(context)` (replace) or `.push(context)` (stack).

Add a screen (recipe):
1. Screen in `features/<x>/presentation/screens/`.
2. `features/<x>/presentation/routes/<x>_route.dart` with `@TypedGoRoute<XRoute>(path: RouteConstants.x)`, `part '<x>_route.g.dart'`.
3. Path in `core/constants/route_constants.dart`.
4. `make gen`, then add `$xRoute` to `appRoutes` in `app/router/app_router.dart`.
5. If the page needs a login, nothing more (the guard covers every route). For a role/permission check extend `authRedirect` and its test.

## 4. Cross-cutting concerns

| Concern | Implementation |
|---|---|
| Config / flavors | `AppConfig` (+ prod guard in `validate()`), entry points per flavor, optional `env/<flavor>.json` overrides |
| Networking | `ApiClient` (Dio) with Connectivity, Auth, Retry (idempotent only), GlobalError, Log interceptors |
| Connectivity | `ConnectivityService` → `connectivityStatusProvider` → `InternetStatusBanner` |
| Theme | `appThemeProvider` (`Notifier<ThemeMode>`), persisted in SharedPreferences |
| Logging / monitoring | `AppLogger`, `LogRedactor`; global error hooks send uncaught errors to the `ErrorReporter` given to `bootstrap` (default: redacted log) |
| Routing | go_router 18 (`@TypedGoRoute`, `GoRouteData`), routes: Splash (initial), Login, Home; unknown path -> `NotFoundScreen` |
| Codegen | Freezed, json_serializable, go_router_builder via build_runner |

## 5. Known gaps / roadmap

See [ARCHITECTURE_TARGET §6](./ARCHITECTURE_TARGET.md). Note: Splash has no
domain/data layer by design (UI-only; the router guard leaves it).
