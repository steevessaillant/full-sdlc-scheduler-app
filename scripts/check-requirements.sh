#!/usr/bin/env bash
# Checks the requirements catalogue, docs/requirements/catalogue.yml: duplicate or reused IDs, missing
# sources, unknown features. Also runs the tests of these rules.
# Usage: ./scripts/check-requirements.sh [GIT_REF]   the version to compare the IDs with (default: origin/main)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../tests/requirements"

# npm writes .package-lock.json last, so an interrupted or outdated install is repaired.
[ node_modules/.package-lock.json -nt package-lock.json ] || npm ci
npm test
node check.mjs "${1:-origin/main}"
