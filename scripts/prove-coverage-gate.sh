#!/usr/bin/env bash
# Proves that the coverage gate works: adds untested code to both parts of the app and
# expects the gate to fail for both. Works on a temporary copy, never on your files.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
git ls-files --cached --others --exclude-standard -z | tar -c --null --ignore-failed-read -T - | tar -x -C "$copy"
cd "$copy"

cat >src/Scheduler.Domain/Untested.cs <<'CS'
namespace Scheduler.Domain;

public static class Untested
{
    public static int Next(int value) => value + 1;
}
CS
cat >src/scheduler-web/src/untested.ts <<'TS'
export function next(value: number): number {
  const result = value + 1
  return result
}
TS

./scripts/test.sh unit
if output=$(./scripts/coverage.sh gate 2>&1); then
  printf '%s\n' "$output" "The gate let untested code through." >&2
  exit 1
fi
printf '%s\n' "$output"
if [ "$(grep -c '| FAIL |' <<<"$output")" -ne 2 ]; then
  echo "The gate did not fail for both C# and the web app." >&2
  exit 1
fi
echo "Proven: the gate stopped the untested code in C# and in the web app."
