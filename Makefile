# neos_finance - developer command shortcuts.
#
# Per-flavor configuration lives in env/<flavor>.json and is passed with
# --dart-define-from-file (key: BASE_URL; see env/README.md).
# Those files are gitignored and created from env/<flavor>.example.json:
#
#     make env-init
#
# `make dev` and `make staging` create their env file automatically when it is
# missing (the examples use the demo backend). `make prod` and the release
# builds refuse to start without env/prod.json, so a real BASE_URL is chosen
# on purpose.
#
# Android has native flavors (dev/staging/prod: own app name and application
# id, so they install side by side), so every Android run/build needs
# --flavor; these targets pass it. iOS has no native flavors yet.

ENV_DIR := env
FLAVORS := dev staging prod

.DEFAULT_GOAL := help

# Fails with a clear message instead of an opaque build error.
define require_env
$(if $(wildcard $(ENV_DIR)/$(1).json),,$(error Missing $(ENV_DIR)/$(1).json - run 'make env-init', then set a real BASE_URL in it))
endef

# Run/build arguments for one flavor.
flavor_args = --flavor $(1) -t lib/flavors/main_$(1).dart --dart-define-from-file=$(ENV_DIR)/$(1).json

.PHONY: help icons env-init get clean gen watch dev staging prod \
        build-dev build-staging build-apk build-aab fmt analyze test golden-update cov check hooks

## ---------------------------------------------------------------------------
## Setup
## ---------------------------------------------------------------------------

env-init: ## Create missing env/<flavor>.json from the .example.json files
	@for f in $(FLAVORS); do \
	    if [ -f $(ENV_DIR)/$$f.json ]; then \
	        echo "  exists   $(ENV_DIR)/$$f.json"; \
	    else \
	        cp $(ENV_DIR)/$$f.example.json $(ENV_DIR)/$$f.json; \
	        echo "  created  $(ENV_DIR)/$$f.json"; \
	    fi; \
	done
	@echo ""
	@echo "Edit the files - see $(ENV_DIR)/README.md. prod.json needs a real BASE_URL."

# Only creates a missing dev/staging file; never overwrites (order-only prerequisite).
$(ENV_DIR)/dev.json $(ENV_DIR)/staging.json: $(ENV_DIR)/%.json: | $(ENV_DIR)/%.example.json
	cp $(ENV_DIR)/$*.example.json $@

get: ## Fetch dependencies
	flutter pub get

clean: ## Full clean, then re-fetch dependencies
	flutter clean
	flutter pub get

gen: ## Run code generation (Freezed, JSON, routes)
	dart run build_runner build --delete-conflicting-outputs

watch: ## Code generation in watch mode
	dart run build_runner watch --delete-conflicting-outputs

## ---------------------------------------------------------------------------
## Run (debug)
## ---------------------------------------------------------------------------

dev: $(ENV_DIR)/dev.json ## Run the dev flavor
	flutter run $(call flavor_args,dev)

staging: $(ENV_DIR)/staging.json ## Run the staging flavor
	flutter run $(call flavor_args,staging)

prod: ## Run the prod flavor (needs env/prod.json)
	$(call require_env,prod)
	flutter run $(call flavor_args,prod)

## ---------------------------------------------------------------------------
## Build (release). Release builds are signed with the debug key until you add
## your own signing config in android/app/build.gradle.kts.
## ---------------------------------------------------------------------------

build-dev: $(ENV_DIR)/dev.json ## Release APK, dev flavor
	flutter build apk --release $(call flavor_args,dev)

build-staging: $(ENV_DIR)/staging.json ## Release APK, staging flavor
	flutter build apk --release $(call flavor_args,staging)

build-apk: ## Release APK, prod flavor (cleans first, needs env/prod.json)
	$(call require_env,prod)
	flutter clean
	flutter pub get
	flutter build apk --release $(call flavor_args,prod)

build-aab: ## Release App Bundle, prod flavor (cleans first, needs env/prod.json)
	$(call require_env,prod)
	flutter clean
	flutter pub get
	flutter build appbundle --release $(call flavor_args,prod)

## ---------------------------------------------------------------------------
## Quality
## ---------------------------------------------------------------------------

fmt: ## Format code
	dart format lib test

analyze: ## Static analysis (same as CI)
	flutter analyze --fatal-infos

test: ## Run tests (includes test/architecture)
	flutter test

golden-update: ## Regenerate golden images after an intentional UI change
	flutter test --update-goldens test/app/responsive_golden_test.dart
	@echo "Review test/goldens/*.png, then commit them with the UI change."

icons: ## Regenerate the app icon and native splash from AppLogoPainter
	GENERATE_BRAND=1 flutter test test/tool/generate_brand_assets_test.dart
	@# The tools also rewrite Info.plist (reformat + a default key) and break an
	@# Xcode setting in project.pbxproj; keep our copies of both, change only images.
	@cp ios/Runner/Info.plist /tmp/neos_icons_Info.plist
	@cp ios/Runner.xcodeproj/project.pbxproj /tmp/neos_icons_project.pbxproj
	dart run flutter_launcher_icons -f tool/branding/flutter_launcher_icons.yaml
	dart run flutter_native_splash:create --path=tool/branding/flutter_native_splash.yaml
	@cp /tmp/neos_icons_Info.plist ios/Runner/Info.plist
	@cp /tmp/neos_icons_project.pbxproj ios/Runner.xcodeproj/project.pbxproj

cov: ## Coverage report (coverage/html)
	bash scripts/gencov.sh

check: ## Same gates as CI: format check, analyze, tests + coverage minimum
	dart format --output=none --set-exit-if-changed lib test
	flutter analyze --fatal-infos
	flutter test --coverage
	bash scripts/check_coverage.sh 55

hooks: ## Install the git pre-push hook (runs 'make check' before every push)
	git config core.hooksPath .githooks
	@echo "Installed: .githooks/pre-push now runs 'make check'."

## ---------------------------------------------------------------------------
## Help
## ---------------------------------------------------------------------------

help: ## List available targets
	@echo ""
	@echo "neos_finance - make targets"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
	    | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-14s %s\n", $$1, $$2}'
	@echo ""
	@echo "Env files: $(ENV_DIR)/<flavor>.json - run 'make env-init' to create them"
	@echo ""
