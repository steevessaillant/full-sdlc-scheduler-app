# Plan

Status as of 2027-01-01. Jira (project SCRUM) holds the official status; this file gives the order
of the work and the open decisions.

## How we work

- One step at a time, with a report after each.
- Every story and task is in Jira first, and reaches `main` by its own reviewed pull request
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
| Unit test standards, code coverage report and 80% gate | SCRUM-30 | 9 |
| Check on the shared test packages, owner as assignee | SCRUM-111 | 10 |
| Plan changed: one command instead of every 2 hours | SCRUM-113 | 11 |
| `run-full-cicd.sh` and the workflow that builds a story | SCRUM-102 | 12 |

There is no business code yet: only the wiring, `/health/live` and a web page with a heading.
The 17 tests cover those, the layer rules and the unit test standards.

## The goal

The owner starts the pipeline with one command, `run-full-cicd.sh`. It takes the chosen story, or the
next one in Jira. If the story is clear enough, AI builds it, proves each acceptance criterion with a
test, and opens a pull request. If not, it asks its questions in Jira. The owner approves every merge.

Functional coverage is tested this way, one story at a time.

## Next, in this order

Details: [coverage_improvement_plan.md](coverage_improvement_plan.md) (SCRUM-48).

**Now:** the list below, in order. `run-full-cicd.sh` built SCRUM-11, its first story. SCRUM-50 is done.

**Sprint 1: the first feature**

1. SCRUM-50: requirements catalogue
2. **Define**, first feature (SCRUM-37). Ends with the owner's sign-off.
3. SCRUM-39 and SCRUM-51: functional coverage, its gates and its own report
4. **Design**, first feature (SCRUM-38). Ends with the owner's sign-off.
5. **Develop**, tests first: SCRUM-11 (database and Docker), SCRUM-14, 15 and 16 (the feature),
   SCRUM-31 (integration tests on a real SQL Server)

**Next: review and release**

6. SCRUM-54: mutation testing on the business rules
7. SCRUM-56: second AI reviewer, and SCRUM-103: the `review` command
8. SCRUM-34: CD pipeline, on GitHub only

**Then: improve the one-command pipeline, only if needed (SCRUM-96)**

9. SCRUM-52 and 53: an AI agent reads the sources and proposes requirements
10. SCRUM-100: stricter readiness check, SCRUM-101: separate AI agents for tests and code
11. SCRUM-55: warning when a source changes an approved requirement

**Later:** requirements and design for the rest (SCRUM-97 and 98), the 16 other app stories, other
types of source (SCRUM-57), and a cloud deployment from a fork (SCRUM-94).

**Define so far:** the IDs are decided (FR-001 to 012, NFR-001 to 010, US-001 to 028). Only NFR-001
to NFR-004 exist, as unreviewed drafts.

## Decisions taken

- **Hosting (2027-01-01):** GitHub only, with no cloud account. Staging is temporary, inside the
  pipeline. The images contain nothing specific to one cloud, so a fork can deploy them later.
- **Merges:** the owner approves each one.
- **Start of the pipeline (2027-01-01):** by hand, with one command, not every 2 hours.
- **Second AI reviewer:** another Claude model to start, as a setting that can change.

## Open decisions

- Whether to move from Node 22 to Node 24. Support for Node 22 ends in April 2027.
- Gaps in the backlog, to settle in Define: the HTTP code for a duplicate resource name, 403 for a
  non-admin, 503 for a failed readiness check, authentication routes, appointment statuses other than
  Cancelled, the `.ics` content type, and the reminder API.
