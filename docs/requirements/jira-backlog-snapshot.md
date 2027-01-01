# Jira backlog snapshot (source of requirements)

Jira project SCRUM at steevessaillant.atlassian.net. Snapshot taken 2027-01-01. Jira is the
system of record; this file is a read-only copy so the SDLC agents can read it.
Stack: React + TypeScript (Vite), C# ASP.NET Core API on .NET 10, EF Core, SQL Server (database project).
Pipelines: GitHub Actions. This is a test-automation teaching project (see `notes.md`).

Sprint 1 "Walking skeleton" (goal: a tested, CI-built skeleton where a user can create and
list appointments through the API, with the unit and integration test foundations in place):
SCRUM-11, 12, 14, 15, 16, 30, 31, 34, and the tasks and stories 35 to 38, 40 to 42, 45 and 47.
Done so far: SCRUM-12, 35, 36, 40, 41, 42 and 45.

## E1 Project foundation & CI/CD (SCRUM-5)
- SCRUM-11 (5) Solution skeleton: layered .NET 10 solution, web app and test projects (SCRUM-40, done); EF Core on SQL Server without migrations; the database project publishes to an empty server; `docker compose up` starts db, api, web; `install.md`.
- SCRUM-12 (5, done) CI pipeline (GitHub Actions `.github/workflows/ci.yml`): on every PR build, unit, integration, then Playwright E2E, in pyramid order, fail fast; publish test and coverage reports; branch protection on main.
- SCRUM-13 (3) Seed data and one-command local setup; seed never applied in production config.
- SCRUM-3 (3) Health checks (`/health/live`, `/health/ready` with DB check), structured JSON logs with correlation id, global exception handler returning RFC 7807 problem details, covered by integration tests.
- SCRUM-34 (5, task) CD pipeline (GitHub Actions): after CI passes on main build versioned Docker images for api and web, push to GHCR; publish the database `.dacpac` safely before the new API starts, stopping if data would be lost; deploy to staging then smoke test (health + one Playwright journey); production via GitHub Environment with required-reviewer approval and rollback to previous image tag; secrets from GitHub Secrets; documented; script recreates setup.
- SCRUM-37 (8, task) SDLC Define phase: FR, NFR and US documents, reviewer gate, requirements sign-off.
- SCRUM-38 (task) SDLC Design phase: architecture, component specs, ADRs, design sign-off.
- SCRUM-40 (subtask of SCRUM-11, done) Layered, multi-project C# solution.
- SCRUM-42 (5, done) One Allure report for every test layer, with the pyramid, Jira links and history; published from `main`.
- SCRUM-44 (3) The AI review checks library usage against current documentation (Context7).

## E2 Appointment scheduling API & data (SCRUM-6)
- SCRUM-14 (3) DB schema: tables Resource and Appointment (title, start, end, resourceId, status, notes); constraints (end after start, required fields, FKs, indexes on start/resource); schema kept as SQL files in the database project, whose `.dacpac` recreates it from scratch.
- SCRUM-15 (5) `POST /api/appointments` returns 201; validation: title required, end after start, resource exists, else 400 problem details; times stored in UTC.
- SCRUM-16 (3) `GET /api/appointments?from=&to=&resourceId=` sorted by start; `GET /api/appointments/{id}` 200 or 404; range includes overlapping boundaries.
- SCRUM-17 (3) `PUT /api/appointments/{id}` same validation; `DELETE` cancels (soft delete, status Cancelled); 404 unknown; cancelled excluded from default listings.
- SCRUM-18 (5) Double-booking rejected: overlap with another active appointment on same resource returns 409 with the conflicting appointment; back-to-back (end == start) allowed; domain rule unit tested; concurrency-safe via DB-level guard.
- SCRUM-19 (3) Resources CRUD under `/api/resources`; unique required names; resource with future appointments cannot be deleted (409).
- SCRUM-1 (3) Search/filter: `q`, `resourceId`, `status` filters combinable with date range; calendar toolbar search box and filters; friendly empty message.
- SCRUM-4 (3) iCalendar export `GET /api/appointments/export.ics?from=&to=`; recurring series exported with RRULE; Export button; output validated by an iCalendar parser in tests.

## E3 Calendar & scheduling UI (SCRUM-7)
- SCRUM-20 (8) Month/week/day views with previous/next/today; appointments in correct slot, colour-coded by resource; local time zone; filter by resource.
- SCRUM-21 (5) Create-appointment form (title, resource, start, end, notes) opened from a calendar slot; client validation mirrors API; 400/409 shown inline; calendar refreshes without full reload.
- SCRUM-22 (3) Click appointment opens detail panel with edit and cancel; cancel asks confirmation; conflict errors shown clearly.
- SCRUM-23 (3) Resource management screen: list, add, rename, delete; delete blocked with clear message on 409.
- SCRUM-24 (3) Loading, empty and error states with retry; keyboard navigation, ARIA labels; no critical axe violations.
- SCRUM-2 (3) Time zones: API stores/returns UTC ISO 8601; per-user time zone preference; UI renders and submits in it; DST keeps local wall-clock time; unit tests cover DST and cross-zone.

## E4 Recurrence & reminders (SCRUM-8)
- SCRUM-25 (8) Recurring appointments (daily, weekly, monthly): rule with frequency, interval, end date or count; occurrences generated for a range and obey conflict detection; unit tested incl. month-end and DST.
- SCRUM-26 (5) Edit/cancel "this occurrence", "this and following" or "all"; exceptions persisted and shown.
- SCRUM-27 (5) Reminders: per-appointment offset (15 min, 1 h, 1 day); background service sends once via an abstracted notifier (email adapter, fake in tests); cancelled or moved appointments send no stale reminders.

## E5 Authentication & users (SCRUM-9)
- SCRUM-28 (5) Register and sign in with email and password (hashed); API issues JWT; protected endpoints 401 without token; web stores session securely and handles expiry.
- SCRUM-29 (3) Data isolation: appointments and resources scoped to owner; another user's record returns 404; admin role manages resources, standard role cannot.

## E6 Quality & test pyramid (SCRUM-10)
- SCRUM-30 (5) Unit test standards: xUnit + AwesomeAssertions + NSubstitute for C#, Vitest for TS; no I/O in unit tests; CI fails under 80% line coverage of domain/services; documented mix about 70% unit, 20% integration, 10% E2E.
- SCRUM-31 (5) API integration tests: WebApplicationFactory + Testcontainers (SQL Server); each endpoint happy path, validation errors, 404, 409; DB reset between tests.
- SCRUM-32 (3) React component tests: Testing Library + Vitest + MSW; forms, calendar, error and empty states; query by role/label.
- SCRUM-33 (5) Playwright E2E: 5-8 journeys (sign in, create, edit, cancel, double-booking rejected, recurring series); run in CI against docker compose stack; traces only on failure; no retries, condition-based waits.
- SCRUM-43 (3) UI tests start signed in through the API; only the sign-in page test uses the real form. Needs SCRUM-28.
- SCRUM-48 (2, task) Coverage plan and list of sources.

## E7 Bootstrapping and plumbing (SCRUM-46)
- SCRUM-35 (task, done) App bootstrapping.
- SCRUM-36 (task, done) Process description.
- SCRUM-41 (task, done) `install.md` and README links.
- SCRUM-45 (3, done) Setup script, shared Node version and VS Code tasks.
- SCRUM-47 (2, task) Documentation refresh.

## E8 Functional coverage (SCRUM-49)
Details in `coverage_improvement_plan.md`.
- SCRUM-39 (5, task) Link tests to requirements, calculate what is proven, gate in CI.
- SCRUM-50 (3) Requirements catalogue.
- SCRUM-51 (3) Functional coverage on the published report.
- SCRUM-52 (5) Read the listed sources automatically, starting with Jira.
- SCRUM-53 (5) AI agent chooses the sources and proposes the missing requirements.
- SCRUM-54 (5) Mutation testing on the business rules.
- SCRUM-55 (3) Warning when a source changes an approved requirement.
- SCRUM-56 (2) AI review checks that a test proves the requirement it names.
- SCRUM-57 (5) Another type of source, such as a URL or a PDF.
