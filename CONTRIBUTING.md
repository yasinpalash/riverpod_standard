# Contributing

## First-time setup
```bash
make env-init   # create env/*.json (gitignored)
make get        # dependencies
make gen        # codegen (Freezed, JSON, routes)
make hooks      # run `make check` automatically before every push
make dev        # run the app
```

## Workflow
1. Branch from `master`: `feature/<short-name>`, `fix/<short-name>`.
2. Follow [docs/RULEBOOK.md](docs/RULEBOOK.md). `test/architecture` enforces the layer rules.
3. Commit small and focused, imperative subject (`Add login retry`), no unrelated refactors.
4. Before pushing:
   ```bash
   make gen     # if you changed models, routes or providers
   make check   # same gates as CI
   ```
5. Open a PR; the template lists the checklist. CI must be green.

## When things fail
| Failure | Fix |
|---|---|
| Format | `make fmt` |
| Analyzer | fix the warning; CI uses `--fatal-infos` |
| Generated code out of date | `make gen`, commit the result |
| Golden mismatch after an intended UI change | `make golden-update`, review the PNGs, commit |
| Golden mismatch you did not expect | a layout regressed; fix the code, not the image |
| Coverage below 55% | add tests |
