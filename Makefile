.PHONY: help get gen watch env-init dev staging prod fmt analyze test cov check

# Uses env/<flavor>.json when it exists (BASE_URL, APP_NAME overrides).
env_flag = $(if $(wildcard env/$(1).json),--dart-define-from-file=env/$(1).json)

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-10s %s\n", $$1, $$2}'

get: ## Install dependencies
	flutter pub get

gen: ## Run code generation (Freezed, JSON, routes)
	dart run build_runner build --delete-conflicting-outputs

watch: ## Code generation in watch mode
	dart run build_runner watch --delete-conflicting-outputs

env-init: ## Create env/*.json from the examples (never overwrites)
	@for f in dev staging prod; do [ -f env/$$f.json ] || cp env/$$f.example.json env/$$f.json; done

dev: ## Run the dev flavor
	flutter run -t lib/flavors/main_dev.dart $(call env_flag,dev)

staging: ## Run the staging flavor
	flutter run -t lib/flavors/main_staging.dart $(call env_flag,staging)

prod: ## Run the prod flavor
	flutter run -t lib/flavors/main_prod.dart $(call env_flag,prod)

fmt: ## Format code
	dart format lib test

analyze: ## Static analysis (same as CI)
	flutter analyze --fatal-infos

test: ## Run tests (includes test/architecture)
	flutter test

cov: ## Coverage report (coverage/html)
	bash scripts/gencov.sh

check: fmt analyze test ## Format, analyze, test
