# Architecture Target

Where this template is meant to stay, and what is still open. Rules live in
[RULEBOOK.md](./RULEBOOK.md), recipes in [GUIDELINE.md](./GUIDELINE.md), what
exists today in [PROJECT_OVERVIEW.md](./PROJECT_OVERVIEW.md).

**This is not a rewrite.** Keep what is architecturally correct; improve where it
demonstrably helps. Every abstraction must earn its place.

> **Guiding principle:** do not optimize for *more architecture*. Optimize for a
> foundation that is **difficult to misuse**: boring, predictable, type-safe,
> testable, easy to onboard, hard to couple by accident.

---

## 1. Objectives (in priority order)

1. Correct layering and clean feature/core separation
2. Compile-time safety (typed routes, `Either`, Freezed, codegen)
3. Type-safe navigation
4. One composition root (`di/`), no hidden wiring
5. Robust networking: status mapping, retry, one-time 401 handling, one error model
6. Secure configuration and release hygiene
7. Strong lints and tests that enforce the rules
8. Good developer experience without extra machinery

Do not add infrastructure merely because it is a "best practice."

---

## 2. Invariants

Non-negotiable. The work must not weaken them.

```text
presentation -> domain <- data
core         must NOT depend on features   (only core/routes lists screens)
shared       must NOT know any feature
domain       must NOT import Flutter, Riverpod, Dio or platform APIs
domain       must NOT import data, presentation or di
feature A    reaches feature B only through B's presentation providers
di/          is the only place that binds data impls to domain contracts
```

| Invariant | Checked by |
|---|---|
| Layer direction; domain imports no frameworks | `test/architecture` |
| `core` never imports a feature (except `core/routes`); `shared` knows no feature | `test/architecture` |
| Feature data reached only through its own `data`/`di` | `test/architecture` |
| Presentation never imports Dio or `core/network` | `test/architecture` |
| Package imports only | `test/architecture` |
| `core` has no `dart:io` (keeps web builds working) | `test/architecture` |
| Prod rejects non-https or placeholder `BASE_URL` | `test/flavor_config_test.dart` |
| Message chosen by `FailureCode`, never server text | `failure_messages_test.dart` |
| Secrets redacted in logs | `log_redactor_test.dart` |
| Generated code current; format, analyze, tests pass | CI |

Acceptance test for the core/feature boundary: **`core` must still compile if any
one feature is deleted.** The architecture test covers the import side; check it
by hand when adding shared code.

---

## 3. Target architecture

Dependency direction:

```text
        ┌─────────────────────┐
        │    Presentation     │
        │ Flutter + Riverpod  │
        └──────────┬──────────┘
                   ▼  calls use cases only
        ┌─────────────────────┐
        │       Domain        │
        │ Entities / UseCases │
        │ Repository contracts│
        └──────────▲──────────┘
                   │ implements
        ┌──────────┴──────────┐
        │        Data         │
        │ RepositoryImpl      │
        │ Remote / Local DS   │
        └──────────┬──────────┘
          ┌────────┴────────┐
          ▼                 ▼
   ┌────────────┐    ┌──────────────────┐
   │  Dio (API) │    │ Secure / Shared  │
   │            │    │ Preferences      │
   └────────────┘    └──────────────────┘
```

Composition:

```text
         App / Composition Root  (lib/app, lib/features/<f>/di, lib/shared/providers)
                  │
      ┌───────────┴───────────┐
      ▼                       ▼
  Core services         Feature modules
      │                       │
      └────── no feature ─────┘
             dependency from core
```

Read/write flow (online):

```text
Screen -> Notifier -> UseCase -> Repository (contract)
                                      ▲
                          RepositoryImpl -> DataSource -> API / storage
Data returns Either<Failure, T>; the Notifier maps it to UI state.
```

---

## 4. Project structure

```text
lib/
├── app/          composition root: app.dart, bootstrap.dart, global_error_handlers.dart, observers
├── config/       AppConfig per flavor, validation
├── core/         constants, errors, logging, monitoring, network, result, routes,
│                 services, storage, system, theme, typedefs, usecases, utils, widgets
├── features/     <feature>/{data, domain, presentation, di}
├── shared/       app-wide providers (network, storage), no feature knowledge
├── flavors/      main_dev / main_staging / main_prod entry points
└── main.dart
```

Only the dependency rules in §2 are binding. Directory naming alone is not worth
a churn commit.

---

## 5. Workstreams

### 5.1 Core → feature decoupling
`core` knows no feature. `core/routes` is the one exception because it lists
screens. Enforced by `test/architecture`.

### 5.2 Navigation
`auto_route` with generated typed routes in `lib/core/routes/app_route.dart`.
Adding a route means editing `AppRouter.routes` and rerunning codegen, never core
internals. The post-splash target is the pure function `initialRouteFor`.
Unknown paths land on `NotFoundScreen` (wildcard route, kept last); covered by a widget test.

### 5.3 Networking
Boundary: `Notifier -> UseCase -> Repository -> DataSource -> ApiClient (Dio)`.
Forbidden: `Widget -> Dio`, `Notifier -> Dio`. One `ApiClient`; interceptor order:
Connectivity, Auth, Retry, GlobalError, RedactedLog. Timeouts come from
`AppConfig`. Business logic never lives in an interceptor.
**Open:** cancellation maps to `FailureCode.cancelled`, but no feature passes a
`CancelToken` yet.

### 5.4 HTTP status and error mapping
One place maps status to code: `HttpStatusMapper.toCode`. Never write
`if (statusCode == 401)` in repositories or notifiers.

| Condition | `FailureCode` |
|---|---|
| 400 | `badRequest` |
| 401 | `unauthorized` (login 400/401 becomes `invalidCredentials` in the auth repository) |
| 403 / 404 / 409 | `forbidden` / `notFound` / `conflict` |
| 408 | `timeout` |
| 422 | `validation` |
| 429 | `rateLimited` |
| 5xx | `server` |
| no connection / timeout / cancelled | `noConnection` / `timeout` / `cancelled` |
| anything else | `unknown` |

Keep these categories distinct: transport, HTTP/API, validation, authentication
and session, local cache, unexpected programming error.
**Open:** 422 has no field-level messages.

### 5.5 Exceptions and Result
Exactly one strategy: `Either<Failure, T>` (`ResultFuture`).
- Data throws `AppException`; the repository maps with `ExceptionMapper.guard`.
- Domain never knows Dio or platform exceptions.
- Presentation never sees `DioExceptionType` or a raw status code.

### 5.6 Error messages
`Failure.userMessage` is chosen by `FailureCode` only; server text is never
shown. User-facing text lives in `AppStrings` / `failure_messages.dart`, not in
domain or data.
**Open:** no localization yet.

### 5.7 Authentication
- Login, session restore and logout are separate features (`authentication`,
  `session`).
- A 401 on a request that carried a token announces session expiry **once** (until
  a response succeeds), through `NetworkEventBus`; `app.dart` logs out and shows
  one snackbar.
- Login rejects concurrent double submission.
- Tokens only in secure storage.

If token refresh is added later it must: be marked by request metadata
(`Options.extra`), never by path comparison; be single-flight; never refresh
recursively; clear the session when refresh fails; retry the original request only
once.
**Open:** no refresh flow; needs a backend refresh endpoint.

### 5.8 Connectivity
`ConnectivityInterceptor` fails a request fast when no network interface is
available, and the app shows an offline banner. Connectivity means *an interface
is up*, not *the backend is reachable*; the real request decides reachability.
**Open decision:** see §8 D-6 (keep the hard gate or let the request decide).

### 5.9 Dependency injection
Riverpod is the only DI mechanism. No service locator, no second DI system.
`di/` binds data to domain; app-wide singletons (Dio client, storage) live in
`lib/shared/providers`. Notifiers, use cases and repositories are providers, so
tests override them.

### 5.10 Dependencies
For every package ask: used, required by the architecture, duplicated, maintained,
adds coupling? `pubspec.lock` is tracked. Do not upgrade blindly; check Flutter and
Dart constraints.
**Open:** `cupertino_icons` has no import in `lib` or `test`.

### 5.11 Lints and static analysis
`flutter analyze --fatal-infos` runs in CI and in `make analyze`. A static
architecture test (not a lint) guards the layer rules. There is currently no
`analysis_options.yaml`, so Flutter's default lints apply.

### 5.12 Generated code
Never hand-edit `*.g.dart`, `*.freezed.dart`, `*.gr.dart`. CI regenerates and fails
if committed output differs.

### 5.13 Configuration and flavors
`AppConfig` per flavor; only `BASE_URL` comes from `env/<flavor>.json`
(`--dart-define-from-file`). The app name belongs to the flavor, not env. Prod
`validate()` rejects non-https or placeholder hosts at startup. The Makefile
passes `--flavor`, `-t` and the env file together.
**Open:** iOS has no native flavors.

### 5.14 Release configuration
Android flavors have distinct names and application ids.
**Open:** release builds still sign with the debug key and R8/shrinking is not
configured; add a real signing config before shipping. Never commit real credentials.

### 5.15 Secure storage
Tokens only in `flutter_secure_storage` (v11 defaults); never SharedPreferences.
Platform options are explicit: Android AES-GCM + RSA-OAEP, wipe on unreadable data;
iOS `unlocked_this_device`. Nothing reads tokens in the background, so
`first_unlock` is not needed; revisit if background work is added.

### 5.16 Logging and error reporting
One logger; request/response secrets redacted by `LogRedactor`; no `print` in app
code. `bootstrap` installs `FlutterError.onError` and `PlatformDispatcher.onError`
and routes them to `ErrorReporter` (default only logs).
**Open:** no crash-vendor adapter.

### 5.17 Reference feature
`home` (API list, search, pagination) and `authentication` + `session` are the
copy-me examples. Screens compose; widgets live beside them. Keep them small.

### 5.18 Shared widgets and accessibility
Text scaling is not capped. No accessibility audit yet (§6).

### 5.19 Testing
`test/` mirrors `lib/`; mocks via `mocktail`; no real network or storage;
architecture test enforces layers; coverage gate in CI. Add small focused tests for
new critical logic only.

### 5.20 Documentation
Update docs in the same PR when behavior or architecture changes. README setup,
versions, routing, networking, error strategy, DI and flavor sections must match
the code.

---

## 6. Out of scope (on purpose)

| Excluded | Note |
|---|---|
| Local database, offline sync, outbox, background sync | Online-only template; design first, then update the rulebook |
| Crash/analytics vendor | `ErrorReporter` is the integration point |
| Token refresh | Needs a backend refresh endpoint |
| Localization (en/bn) | Strings in `AppStrings` |
| Multi-package modularization | Only if size genuinely demands it |
| Integration-test infrastructure | Unit, widget and architecture tests only |
| Accessibility audits, responsive/tablet layouts | Add when a product needs them |
| Responsive helper utilities | Prefer `MediaQuery` / `LayoutBuilder` |

---

## 7. Claims and verification status

*Verified* = a command was run and passed. *Inspected* = source read, nothing run.
Re-check before relying on a row.

| Claim | Status |
|---|---|
| Layer, import and `dart:io` rules hold | Verified: `test/architecture` |
| Prod guard rejects bad `BASE_URL` | Verified: `flavor_config_test` |
| Messages come from code only; secrets redacted | Verified: `failure_messages_test`, `log_redactor_test` |
| Retry only idempotent requests; 401 logs out once | Verified: interceptor tests |
| Android flavors build with distinct names/ids | Verified: debug APK builds and `aapt2` |
| `domain` has no framework imports | Verified: `test/architecture` |
| No feature-to-feature imports; no `print`; text scale uncapped | Inspected |
| `pubspec.lock` tracked | Inspected |
| Unknown routes show `NotFoundScreen` | Verified: widget test |
| Release signs with the debug key | Inspected: **open, see §5.14** |
| No `CancelToken` use | Inspected: **open, see §5.3** |
| iOS flavors, web build, on-device run | Not verified |

---

## 8. Decisions

**Resolved**

| ID | Question | Decision |
|---|---|---|
| D-1 | Use cases on every path? | Yes: notifiers call use cases only |
| D-2 | Retrofit? | No: hand-written data sources over Dio |
| D-3 | Result strategy? | One: `Either<Failure, T>` |
| D-4 | Localization now? | Deferred; strings in `AppStrings` |
| D-5 | Where does the app name live? | In the flavor; env carries only `BASE_URL` |

**Open (need a human decision)**

| ID | Question | Recommendation |
|---|---|---|
| D-6 | Keep `ConnectivityInterceptor` as a hard gate? | Keep (online-only app, fast clear error); document the reason |
| D-7 | Add token refresh? | Only once the backend refresh endpoint is confirmed |
| D-8 | Restore a project `analysis_options.yaml` with stricter lints? | Owner's call; currently removed |
| D-9 | Add an `ErrorReporter` vendor adapter? | When a crash backend is approved |

---

## 9. Project-level Definition of done

For a release or a large change (per-change checklist: RULEBOOK §13).

**Architecture**
- [ ] `test/architecture` green; no rule edited to make it pass
- [ ] `core` has no dependency on feature implementations
- [ ] `di/` is the only place binding data to domain

**Navigation**
- [ ] Routes are typed; adding one does not edit core internals
- [ ] Unknown routes are handled

**Networking and errors**
- [ ] Dio only inside `core/network` and data sources
- [ ] Every repository method uses `ExceptionMapper.guard`
- [ ] Status handled in `HttpStatusMapper` only
- [ ] Retry only for idempotent requests; 401 logs out once
- [ ] Timeout and cancellation behavior defined

**Error handling**
- [ ] One error model; infrastructure exceptions never reach presentation
- [ ] Users see code-based messages only
- [ ] Unexpected errors reach `ErrorReporter`

**Dependencies and quality**
- [ ] No unused or duplicate packages; `pubspec.lock` tracked
- [ ] `make check` passes (format, `analyze --fatal-infos`, tests)
- [ ] Coverage gate passes (CI); generated code current

**Configuration and security**
- [ ] `env/prod.json` has a real https `BASE_URL`
- [ ] Release signing is not the debug config *(open)*
- [ ] Tokens only in secure storage; logs redacted
- [ ] No secrets in git (`env/*.json` ignored)

**Scope**
- [ ] No unrelated rewrites, no unneeded dependencies, docs updated

---

## 10. Reporting requirements

When finishing a task, report:

- **Changed:** each important modification and why
- **Removed:** files and dependencies, and why
- **Preserved:** decisions intentionally kept
- **Skipped:** items found already fixed or wrong, with evidence
- **Deferred:** what was intentionally not done
- **Verification:** exactly which commands were run and their real results
- **Remaining risks:** real risks only

**Never claim a command passed unless it was run and its output observed.**
Distinguish *verified* (command run) from *inspected* (source read).
