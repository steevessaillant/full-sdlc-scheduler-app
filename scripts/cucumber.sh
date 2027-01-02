#!/usr/bin/env bash
# Builds the Cucumber report (the Gherkin text with the result of each line) from the results that
# scripts/test.sh wrote, then opens it.
# Usage: ./scripts/cucumber.sh [--no-open]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# npm writes .package-lock.json last, so an interrupted or outdated install is repaired.
[ tests/report/node_modules/.package-lock.json -nt tests/report/package-lock.json ] || (cd tests/report && npm ci)
node tests/report/cucumber.mjs

page=TestResults/cucumber-report/index.html
echo "Report: $page"
if [ "${1:-}" != "--no-open" ]; then
  case "$(uname -s)" in
    MINGW* | MSYS*) explorer.exe "$(cygpath -w "$page")" || true ;; # explorer returns 1 even when it works
    Darwin) open "$page" ;;
    *) xdg-open "$page" ;;
  esac
fi
