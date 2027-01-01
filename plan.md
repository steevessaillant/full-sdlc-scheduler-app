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
| Coverage plan and list of sources | SCRUM-48 | 8 |

There is no business code yet: only the wiring, `/health/live` and a web page with a heading.
The 12 tests cover those and the layer rules.

## Next, in this order

Details: [coverage_improvement_plan.md](coverage_improvement_plan.md) (SCRUM-48).

1. SCRUM-30: unit test standards, readable code coverage, 80% gate
2. SCRUM-50: requirements catalogue
3. **Define** (SCRUM-37): fill the catalogue and write the requirements. Ends with the owner's sign-off.
4. SCRUM-39 and SCRUM-51: functional coverage, its gates and its report
5. **Design** (SCRUM-38): architecture and component specs. Ends with the owner's sign-off.
6. **Develop**, tests first: SCRUM-11 (database and Docker), SCRUM-14, 15 and 16 (the first feature),
   SCRUM-31 (integration tests on a real SQL Server)
7. SCRUM-54: mutation testing on the business rules
8. SCRUM-34: CD pipeline
9. SCRUM-52, 53, 55, 56 and 57: requirements read from the sources by an AI agent

**Define so far:** the IDs are decided (FR-001 to 012, NFR-001 to 010, US-001 to 028). Only NFR-001
to NFR-004 exist, as unreviewed drafts.

## Open decisions

- Where staging and production are hosted (needed for SCRUM-34).
- Whether to move from Node 22 to Node 24. Support for Node 22 ends in April 2027.
- Gaps in the backlog, to settle in Define: the HTTP code for a duplicate resource name, 403 for a
  non-admin, 503 for a failed readiness check, authentication routes, appointment statuses other than
  Cancelled, the `.ics` content type, and the reminder API.
