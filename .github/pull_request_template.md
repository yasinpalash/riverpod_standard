## What and why
<!-- One or two lines: what changed and the reason. -->

## Checklist
- [ ] `make check` passes (format, analyze --fatal-infos, tests, coverage)
- [ ] `make gen` run and generated files committed (if models/routes/providers changed)
- [ ] UI changed on purpose: `make golden-update` run and the new `test/goldens/*.png` reviewed
- [ ] New logic has tests; `test/architecture` not edited to make it pass
- [ ] New user-facing text added to `lib/l10n/app_en.arb` (no hardcoded strings)
- [ ] No secrets or real `env/*.json` committed
