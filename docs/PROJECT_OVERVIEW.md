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

```
lib/
├── app/            app.dart (MaterialApp.router, session-expiry listener), bootstrap, global_error_handlers, observers
├── config/         AppConfig + dev/staging/prod configs, config provider
├── core/
│   ├── constants/  api, colors, strings, storage keys, routes
│   ├── errors/     exceptions (data), failures (domain), exception_mapper, error_handler
│   ├── result/     either.dart (Either, Left, Right, map, getOrThrow)
│   ├── typedefs/   ResultFuture<T>, Result<T>, DataMap
│   ├── usecases/   UseCase<T, P>, NoParams
│   ├── network/    ApiClient (Dio), ApiService, interceptors (connectivity, auth, retry, global error, log), event bus, request extras
│   ├── storage/    LocalStorageService (SharedPreferences), SecureStorageService (Keychain/Keystore)
│   ├── services/   connectivity, haptics, micro-interactions
│   ├── routes/     auto_route AppRouter
│   ├── theme/ widgets/ utils/ logging/ monitoring/ system/
├── features/
│   ├── authentication/ {data, di, domain, presentation}
│   ├── session/        {data, di, domain, presentation}
│   ├── home/           {data, di, domain, presentation}
│   └── splash/         {presentation}
├── flavors/        main_dev.dart, main_staging.dart, main_prod.dart
├── shared/providers/app_provider.dart   app-wide infrastructure providers
└── main.dart       defaults to dev flavor
test/
├── architecture/   enforces the dependency rules
├── app/  core/  features/  support/ (fakes)  flavor_config_test.dart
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
  S->>S: wait 2s, HasSession use case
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

- Staging and prod point at the demo backend; set real URLs in `env/*.json`
  before shipping. Prod rejects `http` and placeholder hosts.
- No token refresh (401 logs out); add only if the backend has a refresh endpoint.
- Requires Flutter 3.47+ (`material_ui`).
- No offline cache / `NetworkInfo` (removed as unused); add when required.
- No l10n, analytics or feature-flag abstractions yet.
- Splash has no domain/data layer by design (UI-only, calls `HasSession`).
