#!/usr/bin/env bash
# Recreates the project skeleton (idempotent). Requires: .NET SDK 8, Node 20+.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# ---- API (C# / ASP.NET Core 8) ----
if [ ! -f api/Scheduler.sln ]; then
  mkdir -p api && cd api
  dotnet new sln -n Scheduler
  dotnet new webapi -n Scheduler.Api -o src/Scheduler.Api --use-controllers --no-https
  dotnet new xunit -n Scheduler.Api.Tests -o tests/Scheduler.Api.Tests
  dotnet sln add src/Scheduler.Api tests/Scheduler.Api.Tests
  dotnet add tests/Scheduler.Api.Tests reference src/Scheduler.Api
  cd "$ROOT"
fi

# ---- Web (React + TypeScript + Vite + Vitest) ----
if [ ! -f web/package.json ]; then
  npm create vite@latest web -- --template react-ts
  (cd web && npm install && npm install -D vitest jsdom @testing-library/react @testing-library/jest-dom @testing-library/user-event)
fi
echo "Scaffold ready."
