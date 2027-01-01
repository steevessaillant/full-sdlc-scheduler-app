# Plan

Status as of 2027-01-01. This file is the working plan. It is updated at every checkpoint.

## Working agreement

- **Report to the user after every step.** No more than one step at a time without a
  report. Each report says what was done, what was verified, what failed, and what comes
  next.
- **Stop when asked.** Background agents are stopped and the state is reported.
- **Everything created has a script that recreates it** (in `/scripts`).
- **Pipelines are GitHub Actions only.**
- **Pull requests only; nothing is pushed directly to `main`.** Every story and task is tracked in Jira and reviewed (see `sdlc-description.md`). The only exemption is SCRUM-35 "App bootstrapping".
- This is a **teaching project for test automation**. The app is a vehicle (see `notes.md`).

## Where things are

| Item | State |
|---|---|
| Jira SCRUM backlog: 6 epics (SCRUM-5..10), 28 stories/tasks (SCRUM-1..4, 11..34) | Done |
| SCRUM-35 App bootstrapping | Done (exempt from review) |
| SCRUM-36 process description (`sdlc-description.md`) | In review (this pull request) |
| SCRUM-37 Define, SCRUM-38 Design, SCRUM-39 test traceability | To do |
| Jira Sprint 1 "Walking skeleton" (planned, not started): SCRUM-11, 12, 14, 15, 16, 30, 31, 34 | Done |
| GitHub repo `steevessaillant/full-sdlc-scheduler-app`; user has cloned to `C:\sources\ai\agentic\full-ci-cd\example\ghactions` | Done |
| Scaffold (API + web) and `scripts/scaffold.sh`; `dotnet build` and `npm run build` pass | Done |
| `README.md`, `notes.md`, `CLAUDE.md`, `.gitignore` | Done |
| SDLC Phase 1, Prepare | Completed, gate PASS |
| SDLC Phase 2, Define | **In progress, stopped by the user** |
| SDLC Phases 3 to 7 | Not started |
| Application code, tests, Docker, GitHub Actions workflows | **None exist yet** |

### Define phase detail

- Analysts finished: source, test and NFR (their findings shaped the ID allocation).
- ID allocation decided: FR-001..012, NFR-001..010, US-001..028 (one user story per Jira
  story, in ascending Jira key order).
- Authors were stopped mid-run. On disk:
  - `docs/requirements/functional/`: empty.
  - `docs/requirements/user-stories/`: empty.
  - `docs/requirements/nonfunctional/`: 4 **unreviewed partial drafts** (NFR-001 to NFR-004).
    They were written by an agent that was stopped and have not been checked.
- Not done: FR and US authoring, NFR-005 to NFR-010, the requirement reviewer gate,
  `traceability-matrix.md`, `review-checklist.md`, requirement counts, the requirements
  sign-off by the user.

## Next steps (one at a time, report after each)

1. **Resume Define authoring**, one author at a time (FR, then NFR, then US). Report after
   each. *Decision for the user: resume, or change the approach.*
2. Run the requirement reviewer gate (7 points). Write the traceability matrix and review
   checklist. Record requirement counts.
3. **User sign-off checkpoint on the requirements** (required, cannot be skipped).
4. Phase 3 Design: architecture, component specs, ADRs. Another user sign-off checkpoint.
5. Phase 4 Develop, Sprint 1, following the order below.
6. Phases 5 to 7: Verify, Release, Operate.

### Sprint 1 build order (Develop)

1. SCRUM-11 skeleton: EF Core + SQL Server, `docker compose`, README.
2. SCRUM-30 unit test standards: FluentAssertions, NSubstitute, Vitest config and a
   `test` script, 80% coverage gate. Upgrade the old xunit and Test.Sdk.
3. SCRUM-14 schema and migrations, then SCRUM-15 create and SCRUM-16 list endpoints
   (tests first).
4. SCRUM-31 API integration tests with Testcontainers (SQL Server).
5. SCRUM-12 CI workflow (`.github/workflows/ci.yml`): unit, then integration, then E2E.
6. SCRUM-34 CD workflow: Docker images to GHCR, migrations, staging, smoke test, manual
   approval for production, rollback.

## Open questions for the user

- Approve the approach for Define (one author at a time, with a report after each).
- Staging and production hosting target for the CD pipeline (unspecified in Jira).
- ~~Push straight to `main` vs pull requests~~: resolved, pull requests from now on
  (`sdlc-description.md`). Branch protection on `main` still has to be enabled in GitHub.
- Gaps the backlog leaves open (recorded as open questions in the requirements): HTTP code
  for a duplicate resource name, 403 for non-admin, 503 for a failed readiness check, auth
  routes, appointment statuses beyond Cancelled, `.ics` content type, reminder API.
- Jira hygiene: SCRUM-1 to SCRUM-4 were rewritten from placeholders. They are in the
  backlog, not in Sprint 1.

## Tooling notes

- Container has .NET SDK 8 (installed via apt), Node 22, Docker. No Playwright browsers
  have been installed for the project yet.
- Your skill library has no skills for Playwright, C#, React, TypeScript or SQL, so those
  come from built-in knowledge.
- SDLC state is in `docs/requirements/sdlc-metadata.yml`. Never edit it by hand; use
  `sdlc-state.mjs`.
