#!/usr/bin/env bash
# Runs the tests in pyramid order and stops at the first layer that fails.
# Usage: ./scripts/test.sh [unit|integration|e2e|all]   (default: all)
# First run of e2e on a new machine: (cd tests/e2e && npx playwright install chromium)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

install() { [ -d "$1/node_modules" ] || (cd "$1" && npm ci); }

# Writes results and coverage to TestResults/<project>.
dotnet_test() {
  dotnet test "tests/$1" --logger trx --collect "XPlat Code Coverage" --results-directory "TestResults/$1"
}

unit() {
  echo "== Unit =="
  dotnet_test Scheduler.ArchitectureTests
  dotnet_test Scheduler.Domain.UnitTests
  dotnet_test Scheduler.Application.UnitTests
  install src/scheduler-web
  (cd src/scheduler-web && npm test)
}

integration() {
  echo "== Integration =="
  dotnet_test Scheduler.Api.IntegrationTests
}

e2e() {
  echo "== End-to-end =="
  install src/scheduler-web
  install tests/e2e
  (cd tests/e2e && npm test -- --trace "${E2E_TRACE:-retain-on-failure}")
}

case "${1:-all}" in
  unit | integration | e2e) "$1" ;;
  all) unit; integration; e2e ;;
  *) echo "Usage: $0 [unit|integration|e2e|all]" >&2; exit 2 ;;
esac
