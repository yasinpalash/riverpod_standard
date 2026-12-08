# `env/` - per-flavor build configuration

Each flavor reads one JSON file here. The `Makefile` passes it to Flutter as
`--dart-define-from-file=env/<flavor>.json`.

| File | In git? | Purpose |
|------|---------|---------|
| `dev.example.json`, `staging.example.json`, `prod.example.json` | **Yes** | Templates with safe defaults |
| `dev.json`, `staging.json`, `prod.json` | **No** (gitignored) | Your real values. Never commit |

## Setup

```bash
make env-init     # copies every missing <flavor>.example.json to <flavor>.json (never overwrites)
```

`make dev` and `make staging` do this for you when the file is missing.
`make prod`, `make build-apk` and `make build-aab` **require** `env/prod.json`
and stop with a clear message otherwise.

## Keys

| Key | Meaning | Empty / missing |
|-----|---------|-----------------|
| `BASE_URL` | API base URL | The flavor's built-in default (`lib/config/app_config.dart`, the demo backend) |

Read in `lib/app/bootstrap.dart`, applied by `AppConfig.applyOverrides`, then
checked by `AppConfig.validate()`. In **prod**, `BASE_URL` must be `https` and
not a placeholder (`localhost`, `example.com`, `your-company.com`, ...); the app
refuses to start otherwise.

## Where the app name lives (not in `env/`)

The name is a property of the **flavor**, not of the environment file:

| What | Where | dev / staging / prod |
|------|-------|----------------------|
| Launcher name + application id | `android/app/build.gradle.kts` (`productFlavors`) | `Riverpod Standard Dev` / `... Staging` / `Riverpod Standard`; ids `com.example.riverpod_standard.dev` / `.staging` / (none) |
| In-app name (`MaterialApp.title`) | `lib/config/app_config.dart` (`devConfig`, ...) | same three names |

Change them there (and replace `com.example` with your own id) when you adopt
this template. iOS has no native flavors yet, so its name and bundle id are
shared by all flavors.

## Adding a key

1. Add it to all three `*.example.json` files and document it above.
2. Read it with `const String.fromEnvironment('KEY')` in `bootstrap.dart`.
3. Validate it in `AppConfig.validate()` when a wrong value is dangerous.
