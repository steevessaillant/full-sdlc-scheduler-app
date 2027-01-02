#!/usr/bin/env bash
# Fails when a NuGet or npm dependency, direct or transitive, has a known High or Critical CVE.
# Lower severities are printed but do not fail the scan.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
failed=0

echo "== NuGet =="
dotnet restore
report=$(dotnet list package --vulnerable --include-transitive)
echo "$report"
if grep -qE '^ *>.*(High|Critical)' <<<"$report"; then failed=1; fi

for project in src/scheduler-web tests/e2e tests/report tests/requirements tests/code-coverage; do
  echo "== npm: $project =="
  (cd "$project" && npm audit --package-lock-only --audit-level=high) || failed=1
done

[ "$failed" -eq 0 ] || echo "High or Critical vulnerabilities found, or a scan failed." >&2
exit "$failed"
