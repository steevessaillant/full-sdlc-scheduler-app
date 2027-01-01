#!/usr/bin/env bash
# Builds and lints everything. CI runs this same script.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

dotnet build
dotnet format whitespace --verify-no-changes --no-restore
(cd src/scheduler-web && npm ci && npm run lint && npm run build)
(cd tests/e2e && npm ci && npm run typecheck)
