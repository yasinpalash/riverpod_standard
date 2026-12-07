#!/usr/bin/env bash
# Runs tests with coverage and builds an HTML report in coverage/html.
set -euo pipefail
cd "$(dirname "$0")/.."

command -v genhtml >/dev/null || { echo "lcov not found (brew install lcov)"; exit 1; }

flutter test --coverage

# Drop generated files from the report.
lcov --remove coverage/lcov.info \
  '**/*.g.dart' '**/*.freezed.dart' '**/*.gr.dart' \
  -o coverage/lcov.info --ignore-errors unused

genhtml coverage/lcov.info -o coverage/html
echo "Report: coverage/html/index.html"
[ "$(uname)" = "Darwin" ] && open coverage/html/index.html || true
