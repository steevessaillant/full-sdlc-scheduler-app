#!/usr/bin/env bash
# Builds one Allure report from the results that scripts/test.sh wrote, then opens it.
# Usage: ./scripts/report.sh [--no-open]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [ ! -d TestResults/allure-results ]; then
  echo "No test results yet. Run ./scripts/test.sh first." >&2
  exit 1
fi

cd tests/report
# npm writes .package-lock.json last, so an interrupted or outdated install is repaired.
[ node_modules/.package-lock.json -nt package-lock.json ] || npm ci
npx allure generate --clean ../../TestResults/allure-results
# Allure has no option to turn off its usage tracking, so remove the script tag.
sed -i '/googletagmanager\.com/d' ../../TestResults/allure-report/index.html
echo "Report: TestResults/allure-report/index.html"

if [ "${1:-}" != "--no-open" ]; then
  echo "Press Ctrl+C to stop."
  npx allure open ../../TestResults/allure-report
fi
