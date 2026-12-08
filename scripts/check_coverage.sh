#!/usr/bin/env bash
# Fails when line coverage (generated files excluded) is below a minimum.
# Usage: scripts/check_coverage.sh [min_percent]   (default 55)
set -euo pipefail
cd "$(dirname "$0")/.."

min="${1:-55}"
file="coverage/lcov.info"
[ -f "$file" ] || { echo "Run 'flutter test --coverage' first"; exit 1; }

awk -F'[:,]' -v min="$min" '
  /^SF:/ { skip = ($2 ~ /\.(g|freezed|gr)\.dart$/) }
  /^DA:/ && !skip { total++; if ($3 > 0) hit++ }
  END {
    pct = total ? 100 * hit / total : 0
    printf "Line coverage: %.1f%% (minimum %s%%)\n", pct, min
    exit (pct + 0 < min + 0)
  }
' "$file"
