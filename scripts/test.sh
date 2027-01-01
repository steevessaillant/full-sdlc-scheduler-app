#!/usr/bin/env bash
# Runs the tests in pyramid order and stops at the first layer that fails.
# Usage: ./scripts/test.sh [unit|integration|e2e|all]   (default: all)
# First run of e2e on a new machine: (cd tests/e2e && npx playwright install chromium)
# Every test also writes an Allure result, labelled with its layer. See scripts/report.sh.
# Unit and integration tests also measure code coverage. See scripts/coverage.sh.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# npm writes .package-lock.json last, so an interrupted or outdated install is repaired.
install() {
  [ "$1/node_modules/.package-lock.json" -nt "$1/package-lock.json" ] || (cd "$1" && npm ci)
}

# Writes results and coverage to TestResults/<project>.
dotnet_test() {
  rm -rf "TestResults/$1" # or older coverage would be counted too
  dotnet test "tests/$1" --logger trx --collect "XPlat Code Coverage" --results-directory "TestResults/$1"
}

unit() {
  echo "== Unit =="
  export ALLURE_LABEL_layer=unit
  dotnet_test Scheduler.ArchitectureTests
  dotnet_test Scheduler.Domain.UnitTests
  dotnet_test Scheduler.Application.UnitTests
  install src/scheduler-web
  (cd src/scheduler-web && npm test -- --coverage)
  # So that the coverage report says which part of the app each folder belongs to.
  sed -i 's/<package name="/&scheduler-web./' TestResults/scheduler-web/cobertura-coverage.xml
}

integration() {
  echo "== Integration =="
  export ALLURE_LABEL_layer=integration
  dotnet_test Scheduler.Api.IntegrationTests
}

e2e() {
  echo "== End-to-end =="
  export ALLURE_LABEL_layer=e2e
  install src/scheduler-web
  install tests/e2e
  (cd tests/e2e && npm test -- --trace "${E2E_TRACE:-retain-on-failure}")
}

case "${1:-all}" in
  unit | integration | e2e) "$1" ;;
  all) rm -rf TestResults/allure-results; unit; integration; e2e ;;
  *) echo "Usage: $0 [unit|integration|e2e|all]" >&2; exit 2 ;;
esac
