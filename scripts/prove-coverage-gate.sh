#!/usr/bin/env bash
# Proves that the coverage gate works: plants untested code in both parts of the app and
# expects the gate to fail for both. Works on a temporary copy, never on your files.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
git ls-files --cached --others --exclude-standard -z | tar -c --null --ignore-failed-read -T - | tar -x -C "$copy"
cd "$copy"

# Plants as many untested lines as each part has now, so that its coverage falls to 50% at most.
count() { find "$@" -type f \( -name '*.cs' -o -name '*.ts' -o -name '*.tsx' \) -exec cat {} + | wc -l; }
csharp=$(count src/Scheduler.Domain src/Scheduler.Application)
web=$(count src/scheduler-web/src)
{
  printf 'namespace Scheduler.Domain;\n\npublic static class Untested\n{\n'
  for ((i = 1; i <= csharp; i++)); do echo "    public static int Next$i(int value) => value + $i;"; done
  echo '}'
} >src/Scheduler.Domain/Untested.cs
for ((i = 1; i <= web; i++)); do echo "export const next$i = (value: number): number => value + $i"; done >src/scheduler-web/src/untested.ts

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
