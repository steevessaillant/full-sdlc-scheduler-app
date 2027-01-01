#!/usr/bin/env bash
# Starts the database, API and web app with docker compose, checks the API health and the web page,
# then removes everything it started. Needs Docker. Run by hand; not in CI yet.
# Usage: ./scripts/compose-smoke.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

created_env=0
if [ ! -f .env ]; then
  cp .env.example .env
  created_env=1
fi
cleanup() {
  docker compose down --volumes --remove-orphans
  if [ "$created_env" -eq 1 ]; then rm -f .env; fi
}
trap cleanup EXIT

docker compose up --build --detach --wait --wait-timeout 600 api web

check() { # <name> <url> <expected text>
  local body
  body=$(curl --silent --fail --retry 10 --retry-delay 2 --retry-connrefused "$2")
  case "$body" in
    *"$3"*) echo "ok: $1" ;;
    *) echo "FAIL: $1 did not contain '$3'" >&2; exit 1 ;;
  esac
}

check "API health" http://localhost:5214/health/live Healthy
check "Web page" http://localhost:8080/ '<div id="root">'
echo "Compose smoke test passed."
