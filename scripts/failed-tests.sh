#!/usr/bin/env bash
# Lists the tests that failed in the last test run, one per line. Prints nothing if none failed.
# Needs jq. Usage: ./scripts/failed-tests.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

mkdir -p TestResults/allure-results
find TestResults/allure-results -name '*-result.json' -exec cat {} + |
  jq -rs 'map(select(.status == "failed" or .status == "broken") | "* \(.fullName)") | unique | .[]'
