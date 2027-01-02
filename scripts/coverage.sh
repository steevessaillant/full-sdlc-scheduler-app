#!/usr/bin/env bash
# Shows and checks the code coverage that scripts/test.sh measured. Run the tests first.
# Usage: ./scripts/coverage.sh [--no-open]   builds one readable report for C# and TypeScript, all layers
#        ./scripts/coverage.sh gate          fails if the unit tests cover less than 80% of the lines
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

case "${1:-}" in
  gate | "" | --no-open) ;;
  *) echo "Usage: $0 [gate|--no-open]" >&2; exit 2 ;;
esac

# npm writes .package-lock.json last, so an interrupted or outdated install is repaired.
[ tests/code-coverage/node_modules/.package-lock.json -nt tests/code-coverage/package-lock.json ] || (cd tests/code-coverage && npm ci)
node tests/code-coverage/report.mjs "$@"
if [ "${1:-}" = gate ]; then exit; fi

page=TestResults/coverage-report/index.html
echo "Report: $page"
if [ "${1:-}" != "--no-open" ]; then
  case "$(uname -s)" in
    MINGW* | MSYS*) explorer.exe "$(cygpath -w "$page")" || true ;; # explorer returns 1 even when it works
    Darwin) open "$page" ;;
    *) xdg-open "$page" ;;
  esac
fi
