# CLAUDE.md
This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

`full-sdlc-scheduler-app` is an appointment scheduler built as a **teaching project for test automation**. The app is only a vehicle; the emphasis is the test pyramid (about 70% unit / 20% integration / 10% E2E) and CI/CD. See `notes.md`.

- Remote: https://github.com/steevessaillant/full-sdlc-scheduler-app (branch `main`). **Pull requests only**: never push directly to `main`. Every story and task is tracked in Jira and goes through review; see `sdlc-description.md`. Branches are `feature/SCRUM-<n>-<slug>`; commit messages start with the Jira key. (Exception: SCRUM-35 "App bootstrapping", done before this process.)
- CI/CD is GitHub Actions only (`.github/workflows`, not yet written).
- Backlog: Jira project SCRUM (steevessaillant.atlassian.net). Epics E1-E6 = SCRUM-5..10; stories SCRUM-1..4 and 11..33; CD task SCRUM-34, process and SDLC tasks SCRUM-35..39. Sprint 1 is "Walking skeleton".
- SDLC state lives in `docs/requirements/sdlc-metadata.yml`. Never hand-edit it; use the `sdlc-state.mjs` script.

## Hard rules

- **CRITICAL: Never guess. If you are not sure, search the web, then weigh your options.**
- **Everything created must have a script that recreates it** (scaffold, database and migrations, seed data, pipeline, Docker, test runs). Put scripts in `/scripts`.
- Commit messages end with:
  ```
  Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_01L2voNE1HLP6vEroWPZogW7
  ```

## Toolchain

.NET SDK 8.0 and Node 22 (scaffold needs .NET 8, Node 20+). Bootstrap with `./scripts/scaffold.sh` (idempotent; creates `api/` and `web/` only if missing).

## Commands

Backend (run from `api/`):
- Build: `dotnet build` (0 warnings/errors currently)
- Test: `dotnet test`
- Single test: `dotnet test --filter "FullyQualifiedName~TestName"`
- Coverage: `dotnet test --collect:"XPlat Code Coverage"` (not yet run)
- Run: `dotnet run --project src/Scheduler.Api`

Frontend (run from `web/`):
- Install: `npm ci` (or `npm install`)
- Build: `npm run build` (`tsc -b && vite build`)
- Lint: `npm run lint` (oxlint, not ESLint)
- Dev server: `npm run dev`
- Tests: `npx vitest run` (single file: `npx vitest run path/to/file.test.tsx`). It currently exits 1 because there are no test files, and there is no `test` script or vitest config yet.

No formatter is configured in either stack.

## Architecture

Two independent projects in one repo:

- `api/Scheduler.sln`
  - `src/Scheduler.Api`: net8.0 Web API with controllers and Swashbuckle 6.6.2. It is still the unmodified webapi template, including the WeatherForecast sample.
  - `tests/Scheduler.Api.Tests`: xunit 2.4.2, Test.Sdk 17.6.0 (old), coverlet.collector. It has one empty placeholder test.
- `web/`: Vite react-ts app (React 19, TypeScript, vite 8, vitest 5, React Testing Library, jsdom). `App.tsx` is still the counter demo.

## Planned, not yet present

Do not assume these exist:
- Domain: appointments, resources, recurrence, reminders, JWT auth, iCalendar export
- EF Core + SQL Server (Docker) and migrations
- Testcontainers integration tests; xUnit with FluentAssertions and NSubstitute
- Web tests: vitest config, `test` script, MSW
- Playwright E2E
- GitHub Actions CI and CD workflows
- Dockerfiles and compose
- A real README (currently one line) and ADRs/design docs
