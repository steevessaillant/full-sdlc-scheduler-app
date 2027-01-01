# Plan

Status as of 2027-01-01. Jira (project SCRUM) holds the official status; this file gives the order
of the work and the open decisions.

## How we work

- One step at a time, with a report after each.
- Every story and task is in Jira first, and reaches `main` by a reviewed pull request
  (see [sdlc-description.md](sdlc-description.md)).
- Everything created has a script that recreates it, in `/scripts`.
- The app is a vehicle. The subject is test automation and CI/CD (see [notes.md](notes.md)).

## Done

| Work | Jira | Pull request |
|---|---|---|
| App bootstrapping | SCRUM-35 | none (agreed exception) |
| Process description | SCRUM-36 | 1 |
| Layered C# solution, database project, web app, test projects | SCRUM-40 | 2 |
| CI pipeline, quality gate, AI review, human approval | SCRUM-12 | 3 |
| Install guide | SCRUM-41 | 4 |
| Setup script, shared Node version, VS Code tasks | SCRUM-45 | 5 |
| Allure report for every test layer | SCRUM-42 | 6 |
| Documentation refresh | SCRUM-47 | 7 |

There is no business code yet: only the wiring, `/health/live` and a web page with a heading.
The 12 tests cover those and the layer rules.

## Next, in this order

[coverage_improvement_plan.md](coverage_improvement_plan.md) (SCRUM-48) proposes to start with the
coverage work, SCRUM-30 and the requirements catalogue. Once approved, its order replaces this one.

1. **Define** (SCRUM-37): functional requirements, non-functional requirements, then user stories,
   with a report after each. Ends with the owner's sign-off.
2. **Design** (SCRUM-38): architecture and component specs. Ends with the owner's sign-off.
3. **Develop**, Sprint 1, tests first:
   1. SCRUM-30: unit test standards and the 80% coverage gate
   2. SCRUM-11: EF Core, SQL Server and Docker Compose
   3. SCRUM-14: database tables
   4. SCRUM-15 and SCRUM-16: create and list appointments
   5. SCRUM-31: API integration tests on a real SQL Server
   6. SCRUM-34: CD pipeline

The owner can take SCRUM-30 earlier. Until the domain has code, the coverage gate has almost
nothing to measure.

**Define so far:** the IDs are decided (FR-001 to 012, NFR-001 to 010, US-001 to 028). Only NFR-001
to NFR-004 exist, as unreviewed drafts.

## Open decisions

- Where staging and production are hosted (needed for SCRUM-34).
- Whether to move from Node 22 to Node 24. Support for Node 22 ends in April 2027.
- Gaps in the backlog, to settle in Define: the HTTP code for a duplicate resource name, 403 for a
  non-admin, 503 for a failed readiness check, authentication routes, appointment statuses other than
  Cancelled, the `.ics` content type, and the reminder API.
