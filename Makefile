.PHONY: help get gen watch dev staging prod fmt analyze test cov check

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-10s %s\n", $$1, $$2}'

get: ## Install dependencies
	flutter pub get

gen: ## Run code generation (Freezed, JSON, routes)
	dart run build_runner build --delete-conflicting-outputs

watch: ## Code generation in watch mode
	dart run build_runner watch --delete-conflicting-outputs

dev: ## Run the dev flavor
	flutter run -t lib/flavors/main_dev.dart

staging: ## Run the staging flavor
	flutter run -t lib/flavors/main_staging.dart

prod: ## Run the prod flavor
	flutter run -t lib/flavors/main_prod.dart

fmt: ## Format code
	dart format lib test

analyze: ## Static analysis (same as CI)
	flutter analyze --fatal-infos

test: ## Run tests (includes test/architecture)
	flutter test

cov: ## Coverage report (coverage/html)
	bash scripts/gencov.sh

check: fmt analyze test ## Format, analyze, test
