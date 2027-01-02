# CLAUDE.md
This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

`full-sdlc-scheduler-app` is an appointment scheduler built as a **teaching project for test automation**. The app is only a vehicle; the emphasis is the test pyramid (about 70% unit / 20% integration / 10% E2E) and CI/CD. See `notes.md`.

- Remote: https://github.com/steevessaillant/full-sdlc-scheduler-app (branch `main`). **Pull requests only**: never push directly to `main`. Every story and task is tracked in Jira and goes through review; see `sdlc-description.md`. Branches are `feature/SCRUM-<n>-<slug>`; commit messages start with the Jira key. (Exception: SCRUM-35 "App bootstrapping", done before this process.)
- CI/CD is GitHub Actions only (`.github/workflows/ci.yml`; merge gate in ADR-002). `ai-developer.yml` builds one Jira story with AI and opens its pull request, and the last job of `ci.yml` closes the issue when the pipeline on `main` has passed (ADR-004).
- Backlog: Jira project SCRUM (steevessaillant.atlassian.net). One product epic = one feature, one product story = one vertical slice from screen to database (`methodology.md`). Product epics: E2 "Book and manage appointments" = SCRUM-6, E3 "Calendar views" = SCRUM-7, E4 "Recurring appointments" = SCRUM-8, E5 "Sign-in and permissions" = SCRUM-9, E10 "Prevent double bookings" = SCRUM-142, E11 "Manage resources" = SCRUM-143, E12 "Reminders" = SCRUM-144. Plumbing epics: E1 = SCRUM-5, E6 = SCRUM-10, E7 "Bootstrapping and plumbing" = SCRUM-46 (repository, process docs, PC setup), E8 "Functional coverage" = SCRUM-49; E9 "One-command pipeline" = SCRUM-96; stories SCRUM-1..4 and 11..33; CD task SCRUM-34, tasks and later stories SCRUM-35..57, 94, 97..103, 111, 113, 118, 124, 127, 130, 131, 134, 136, 138, 140, 145, 147 and 149; "Update docs" subtasks SCRUM-58..93, 95, 104..110, 112, 119, 125, 128, 132, 133, 135, 137, 139, 141, 146, 148 and 150; bugs and tests of SCRUM-102 = SCRUM-114..117, 120..123 and 126, of SCRUM-127 = SCRUM-129 (see `docs/requirements/jira-backlog-snapshot.md`). Sprint 1 is "Walking skeleton".
- SDLC state lives in `docs/requirements/sdlc-metadata.yml`. Never hand-edit it; use the `sdlc-state.mjs` script.

## Hard rules

- **CRITICAL: Never guess. If you are not sure, search the web, then weigh your options.**
- **NON-NEGOTIABLE: respect the Jira Scrum steps when using the methodology** (`sdlc-description.md`, section 2):
  1. Before any work, create the issue with its epic, acceptance criteria, story points, assignee and "Update docs" subtask, and put it in the active sprint.
  2. Move it to **En cours** when its branch is created.
  3. Move it to **En cours de revue** when its pull request is opened.
  4. Move it to **Terminé** only when the pipeline on `main` has passed after the merge, and after all its subtasks are **Terminé**.
- **Specify before you code** (`methodology.md`): every rule of a story has real examples, and no question is open, before its first test is written. Never write a guess as a rule: ask the owner, and give the ticket the Jira label `question` until the answer is written into its rules. A new story is a thin vertical slice, never one layer.
- **Functional coverage is 100%**: every rule of a finished story is proven by a passing test at each layer it needs. The 80% gate is for code coverage only.
- **One pull request per story**, with its tests and its documents. The "Update docs" subtask covers the README and every other document the story affects, including `todo.md`.
- **A pull request explains itself.** The reviewer can be anyone, and has not seen the chat: fill in every section of `.github/pull_request_template.md`, with screenshots of anything visible that changed (kept in `docs/images`) and the steps to check it.
- **Verify after every merge, before saying that anything is done:**
  1. The pull request is merged, and the whole pipeline on `main` has finished and passed, **Publish test report** included.
  2. The result itself is right: open the published page, or run what changed. A green pipeline is not enough.
  3. Jira shows the issue and its subtasks as **Terminé**.

  Until then, say "merged, not verified yet", with what is still running. Never say or suggest "done", "live" or "finished". If you cannot check something, say so and ask the owner to look.
- **Create the bug first, then fix it.** Before fixing anything that is broken, create a Jira issue labelled `bug` (the problem, how to reproduce it, what is expected), linked to its story, and add it to `bugs.md`. In the story being built: a subtask of that story, fixed in its pull request. In code already merged: a task of its own, linked to the story, with its own pull request. CI creates the bug for a test that fails on a pull request and for changes requested by the AI review: use that one.
- **A critical bug that cannot wait** (broken `main`, security hole, data loss, blocked merges): fix it yourself, now, in the session. Never leave it to the pipeline or a subagent. It still gets its Jira bug first (active sprint, priority Highest), a test, and its own pull request. See `how_to_ai_fix_bugs.md`.
- **Every issue has an assignee**: the owner, Steeves Saillant.
- **Everything created must have a script that recreates it** (scaffold, database, seed data, pipeline, Docker, test runs). Put scripts in `/scripts`.

## Toolchain

.NET SDK 10 (`global.json`) and Node 22 (`.nvmrc`, also read by CI). `./scripts/scaffold.sh [dir]` recreates the solution layout and never overwrites existing files.

## Commands

Run from the repo root unless stated:
- Build: `dotnet build` (warnings are errors; also builds the database `.dacpac`)
- Build and lint exactly as CI does: `./scripts/build.sh`
- CVE scan: `./scripts/security-scan.sh`
- All tests in pyramid order: `./scripts/test.sh` (or one layer: `unit`, `integration`, `e2e`)
- Test report (Allure, after the tests): `./scripts/report.sh`
- Build a Jira story on GitHub (the owner starts it): `./scripts/run-full-cicd.sh SCRUM-<n>`
- Cucumber report (Gherkin scenarios, after the tests): `./scripts/cucumber.sh`
- Code coverage report: `./scripts/coverage.sh` (Istanbul, ADR-006); 80% gate, as CI runs it: `./scripts/coverage.sh gate`
- Page of the open questions in Jira (needs `JIRA_EMAIL` and `JIRA_API_TOKEN`; CI publishes it): `./scripts/questions-page.sh`
- Check the requirements catalogue (ADR-005): `./scripts/check-requirements.sh`
- Tests of the pipeline scripts (Linux; needs jq): `node --test tests/scripts/*.test.mjs`
- Single C# test: `dotnet test tests/<project> --filter "FullyQualifiedName~TestName"`
- Run the API: `dotnet run --project src/Scheduler.Api` (http://localhost:5214/swagger)
- Run the whole stack (needs Docker and a `.env` copied from `.env.example`): `docker compose up --build`; check it with `bash scripts/compose-smoke.sh`
- Run the worker: `dotnet run --project src/Scheduler.Worker`

Web (from `src/scheduler-web`): `npm ci`, `npm run dev`, `npm run build`, `npm run lint` (oxlint), `npm test`.

Windows PC setup: `scripts/setup.ps1`. VS Code tasks: `.vscode/tasks.json`.

E2E (from `tests/e2e`): `npm ci`, `npx playwright install chromium` once per machine, `npm test`, `npm run typecheck`.

## Architecture

One solution, one project per layer. Rules and reasons are in `docs/design/adrs/ADR-001-layered-solution.md`.

- `src/Scheduler.Domain`, `.Application`, `.Infrastructure`, `.Contracts`, `.Api`, `.Worker`: C# projects. Still mostly empty: only the wiring and `/health/live` exist.
- `src/Scheduler.Database`: SQL database project (`.dacpac`). It owns the schema; do not add EF Core migrations.
- `src/scheduler-web`: React + TypeScript (Vite).
- `tests/`: `Domain.UnitTests` and `Application.UnitTests` (no tests yet), `ArchitectureTests`, `Api.IntegrationTests`, and `e2e` (Playwright with playwright-bdd, TypeScript).

Project references are checked by `LayerDependencyTests`. When you add a source project, add its rule there.
Give each new test class or file its epic, feature, story and Jira issue for the Allure report (ADR-003), as the existing tests do. The layer label comes from `scripts/test.sh`.
Functional tests through the API and in the browser are in Gherkin (ADR-007): `tests/Scheduler.Api.IntegrationTests/Features` with its `Steps`, and `tests/e2e/features` with its `steps`. Every scenario is inside a `Rule`; the tags are the tool (`@api` or `@browser`), the epic, the Jira key, and the rule's ID on the scenario. In C#, read a data table with `ToRows<T>()`, never `CreateSet`. Unit, component and technical integration tests stay plain code.
Follow `docs/unit-test-standards.md` for unit tests (AwesomeAssertions, NSubstitute, no I/O). CI blocks a merge under 80% line coverage by unit tests.
Package versions go in `Directory.Packages.props`, never in a `.csproj`.

## Planned, not yet present

Do not assume these exist:
- Domain: appointments, resources, recurrence, reminders, JWT auth, iCalendar export
- Database tables and EF Core entities (only an empty `SchedulerDbContext` on the `scheduling` schema exists)
- MSW for web tests
- CD workflow (GitHub only, no cloud account; a cloud comes later, from a fork)
- Functional coverage per epic and story (E8). Only the coverage of one story exists, in its pull request
- Design docs other than the ADRs
