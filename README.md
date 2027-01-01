# full-sdlc-scheduler-app

An appointment scheduler (React + TypeScript, C# ASP.NET Core 8 API, SQL Server) built as a
**teaching project for test automation**. The app is only a vehicle: the emphasis is the
test pyramid and the CI/CD pipeline (GitHub Actions). See [notes.md](notes.md).

## Clone locally (Windows)

The project lives at `C:\sources\ai\agentic\full-ci-cd\example\ghactions`:

```powershell
git clone https://github.com/steevessaillant/full-sdlc-scheduler-app C:\sources\ai\agentic\full-ci-cd\example\ghactions
cd C:\sources\ai\agentic\full-ci-cd\example\ghactions
```

## Prerequisites

- .NET SDK 10.0.400 or later (required by C# Dev Kit)
- Node 22
- Docker (planned: SQL Server and integration tests)
- Git Bash or WSL to run the bash scripts in `scripts/`

## Solution layout

```
Scheduler.sln
src/
  Scheduler.Domain            business rules
  Scheduler.Application       use cases
  Scheduler.Infrastructure    database access, email
  Scheduler.Contracts         API request and response types
  Scheduler.Api               HTTP API
  Scheduler.Worker            background jobs
  Scheduler.Database          SQL Server schema (.dacpac)
  scheduler-web               React + TypeScript
tests/
  Scheduler.Domain.UnitTests
  Scheduler.Application.UnitTests
  Scheduler.ArchitectureTests
  Scheduler.Api.IntegrationTests
  e2e                         Playwright + TypeScript
```

The reasons are in [ADR-001](docs/design/adrs/ADR-001-layered-solution.md).

## Build and test

```bash
dotnet build
```

Once per machine, install the browser for the end-to-end tests:

```bash
(cd tests/e2e && npm ci && npx playwright install chromium)
```

Run every test layer in pyramid order:

```bash
./scripts/test.sh
```

## Recreate the layout

```bash
./scripts/scaffold.sh
```
