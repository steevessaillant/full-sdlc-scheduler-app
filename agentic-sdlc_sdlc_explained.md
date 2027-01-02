# The Agentic SDLC explained (for teaching)

Purpose: show students how a piece of work travels from a **business need** to a
**tested, delivered change**, with traceability at every step. The scheduler app is only the
vehicle (see `notes.md`). The subject is the lifecycle, the test pyramid and the CI/CD pipeline.

This file explains the `agentic-sdlc:sdlc` skill, the artifacts it produces, and how they map to
the Jira backlog (project SCRUM).

## 1. The big idea

One chain, every link traceable, nothing orphaned:

```
Jira Epic  ->  Jira Story  ->  User Story (US)  ->  Functional / Non-functional Requirement (FR / NFR)
                                                      |
                                                      v
                       Design (ADR, Component Spec)  ->  PLAN  ->  code + tests  ->  CI  ->  CD
```

Read it both ways:

- **Forward:** why does this code exist? Because of a plan, which implements a design, which
  satisfies a requirement, which came from a story the business asked for.
- **Backward:** if this requirement changes, which stories, designs, tests and pipeline stages
  are affected? The traceability matrix answers that.

## 2. The seven phases

The skill drives seven phases in order. Each phase has specialist subagents and (from Define
onwards) a **gate** that a *different* agent than the author must pass. The reviewer is never the
author.

| # | Phase | What happens | Artifacts | Human sign-off |
|---|---|---|---|---|
| 1 | **Prepare** | Explore the codebase; write `CLAUDE.md` | `CLAUDE.md` | no |
| 2 | **Define** | Analysts read source, tests and config; authors write requirements; a reviewer runs a 7-point gate | `FR-*.md`, `NFR-*.md`, `US-*.md`, traceability matrix | **yes: requirements sign-off** |
| 3 | **Design** | Architecture overview, data flow, component specs, ADRs; a reviewer runs a 9-point gate | architecture docs, `CS-*.md`, `DI-*.md`, `ADR-*.md`, design traceability | **yes: design and ADR sign-off** |
| 4 | **Develop** | Architect writes a persisted `PLAN-NNN`; code author and test author work in parallel; code reviewer approves or asks for changes | `PLAN-NNN.md`, source, tests | no |
| 5 | **Verify** | Coverage gaps vs the matrix, independent review, full suite run twice to catch flaky tests, static and dynamic analysis, user acceptance against the stories | verification reports | no (gate) |
| 6 | **Release** | Release plan, changelog, version bump, build; an 8-point gate. It never commits, tags or pushes by itself. | changelog, release notes | no (gate) |
| 7 | **Operate** | Dependency and security scans, issue triage, delivery metrics, incident reports, feedback that becomes new requirements | operate report | **yes: cycle go/no-go** |

Setup phases (1 to 3) must be complete before Develop, Verify, Release or Operate can start.
Loops are bounded: a gate that fails three times stops and asks a human (`HUMAN_REVIEW_REQUIRED`).
Progress is stored in `docs/requirements/sdlc-metadata.yml`, edited only by the `sdlc-state.mjs`
script, never by hand.

## 3. The artifacts and their IDs

Every acronym is explained in the [glossary](docs/glossary.md).

| Artifact | ID pattern | What it is | Example |
|---|---|---|---|
| Functional requirement | `FR-001` | A capability the system must have ("the system shall...") | FR-005 Double-booking prevention |
| Non-functional requirement | `NFR-001` | A quality: testability, security, accessibility, deployability | NFR-001 Test pyramid 70/20/10 |
| User story | `US-001` | A user-facing slice of value with acceptance criteria; links to the FRs/NFRs it implements | US-012 "reject double bookings" |
| Architecture decision record | `ADR-001` | One decision, its context and consequences | "SQL Server for persistence" |
| Component spec / data item | `CS-001`, `DI-001` | How a component or data structure is designed | Appointment conflict service |
| Plan | `PLAN-001` | The implementation plan a Develop run follows | Sprint 1 walking skeleton |

## 4. How Jira maps to the requirements

Two systems, two jobs:

- **Jira** is the system of record for *work*: what the team does and when (epics, stories,
  sprints, points). It lives at steevessaillant.atlassian.net, project SCRUM.
- **The repo** (`docs/requirements/`) is the system of record for *requirements and design*: the
  durable "what and why", versioned with the code. `docs/requirements/jira-backlog-snapshot.md`
  is a read-only copy of the backlog so the SDLC agents can read it.

The mapping rules:

1. **One Jira story = one User Story (US)**, numbered in ascending Jira key order:
   `US-001 = SCRUM-1`, `US-002 = SCRUM-2`, `US-003 = SCRUM-3`, `US-004 = SCRUM-4`,
   `US-005 = SCRUM-11` ... `US-027 = SCRUM-33`, `US-028 = SCRUM-34`. Each US file records its Jira
   key, story points and whether it is in Sprint 1.
2. **FR is a capability, not a ticket.** One FR is implemented by one or more stories, and a story
   can contribute to more than one FR. (The link is `implements_fr` in the US file.)
3. **A product epic is one capability, so it has one FR** ([methodology.md](methodology.md)). Its stories
   are vertical slices, from the screen to the database. Until 2027-01-02, epics were technical layers:
   the *resources* capability (FR-006) had its API story in one epic and its screen story in another.
   Plumbing epics, such as E1, can have several FRs.
4. **NFRs are cross-cutting.** They do not belong to one epic. They attach to many stories
   (`implements_nfr`) and show up as acceptance criteria and as pipeline gates.

### FR to Jira epic and stories

| FR | Capability | Jira epic | Stories | US |
|---|---|---|---|---|
| FR-001 foundation-health | Skeleton, seed data, health checks, error handling | E1 (SCRUM-5) | SCRUM-11, 13, 3 | US-005, 007, 003 |
| FR-002 ci-cd-pipelines | GitHub Actions CI and CD | E1 (SCRUM-5) | SCRUM-12, 34 | US-006, 028 |
| FR-003 test-suites | Test standards and suites across the pyramid | E6 (SCRUM-10) | SCRUM-30, 31, 32, 33 | US-024 to 027 |
| FR-004 appointments | See, book, choose dates, edit, cancel, search, export | E2 (SCRUM-6) | SCRUM-14, 15, 16, 17, 1, 4 | US-008 to 011, 001, 004 |
| FR-005 conflict-detection | Double-booking prevention | E10 (SCRUM-142) | SCRUM-18 | US-012 |
| FR-006 resources | Resource management | E11 (SCRUM-143) | SCRUM-19, 23 | US-013, 017 |
| FR-007 calendar | Calendar views, booking and editing from them, time zones, accessibility | E3 (SCRUM-7) | SCRUM-20, 21, 22, 24, 2 | US-014 to 016, 018, 002 |
| FR-008 recurrence | Recurring appointments, series edits | E4 (SCRUM-8) | SCRUM-25, 26 | US-019, 020 |
| FR-009 reminders | Appointment reminders | E12 (SCRUM-144) | SCRUM-27 | US-021 |
| FR-010 auth | Sign-in, authorization, data isolation | E5 (SCRUM-9) | SCRUM-28, 29 | US-022, 023 |

FR-011 (calendar export) and FR-012 (time zones) were planned but never written. They are now part of
FR-004 and FR-007, and their numbers are not used again.

### The same mapping seen from the epic side

| Epic | Theme | FRs it delivers |
|---|---|---|
| E1 (SCRUM-5) | Foundation and CI/CD | FR-001, FR-002 |
| E2 (SCRUM-6) | Book and manage appointments | FR-004 |
| E3 (SCRUM-7) | Calendar views | FR-007 |
| E4 (SCRUM-8) | Recurring appointments | FR-008 |
| E5 (SCRUM-9) | Sign-in and permissions | FR-010 |
| E10 (SCRUM-142) | Prevent double bookings | FR-005 |
| E11 (SCRUM-143) | Manage resources | FR-006 |
| E12 (SCRUM-144) | Reminders | FR-009 |
| E6 (SCRUM-10) | Quality and test pyramid | FR-003 |
| E7 (SCRUM-46) | Bootstrapping and plumbing | none: it supports the team, not a product capability |

Note the deliberate wrinkles, good for discussion in class:
- **SCRUM-1** (search and filter) belongs to E2, because finding an appointment is part of managing it,
  but its search box is in the toolbar of the calendar (E3).
- **SCRUM-24** (loading, errors, accessibility) is not a slice: it checks a quality of every screen.
- **SCRUM-34** is a Jira *task*, but it is written as a story (US-028) from the operator's point of
  view so the chain stays uniform.
- Stories added after this numbering (SCRUM-42 to SCRUM-45) get their US numbers in the Define phase.

### NFRs and where they show up

| NFR | Quality | Main stories | Where it is enforced |
|---|---|---|---|
| NFR-001 testability-test-pyramid | 70% unit, 20% integration, 10% E2E | SCRUM-30 to 33 | test suites |
| NFR-002 ci-quality-gates | Fail-fast CI, 80% coverage gate | SCRUM-12, 30 | GitHub Actions CI |
| NFR-003 reproducibility-scripted | Everything recreated by a script | all | `/scripts` |
| NFR-004 security-auth-isolation | JWT, hashed passwords, secrets, isolation | SCRUM-28, 29, 34, 13 | code, CD secrets |
| NFR-005 observability | Health checks, JSON logs, RFC 7807 | SCRUM-3 | API, integration tests |
| NFR-006 accessibility | Keyboard, ARIA, axe clean | SCRUM-24 | component and E2E tests |
| NFR-007 data-integrity | UTC, DB-level conflict guard, schema in the database project | SCRUM-14, 15, 18, 2 | database, integration tests |
| NFR-008 deployability | Versioned images, staging, approval, rollback | SCRUM-34, 11, 33 | GitHub Actions CD |
| NFR-009 maintainability-docs | Docs, lint, strict typing | all | repo |
| NFR-010 compatibility-runtimes | Supported runtimes and platforms | all | CI matrix |

## 5. Walk-through: one story end to end

Take **SCRUM-18** "double bookings rejected" (US-012, implements FR-005, NFR-007, NFR-001):

1. **Jira:** story under epic E2, 5 points, with acceptance criteria.
2. **Define:** US-012 restates it; FR-005 states the rule ("overlap on the same resource returns
   409; back-to-back allowed"); open questions are recorded (do cancelled appointments count?).
3. **Design:** an ADR records *why* the guard is enforced in the database as well as in code; a
   component spec describes the conflict service.
4. **Develop:** the plan schedules it; the test author writes the tests first.
5. **Tests, one per pyramid layer:**
   - *Unit:* the overlap rule, including the back-to-back edge case (no I/O, milliseconds).
   - *Integration:* real SQL Server in a container; two concurrent requests, only one wins (409).
   - *E2E:* Playwright "double booking is rejected" journey through the UI.
6. **CI:** runs unit, then integration, then E2E, and fails fast; a coverage gate protects the
   domain rule.
7. **CD:** ships the image to staging, a smoke test confirms it, a human approves production.
8. **Verify:** the coverage analyst checks that FR-005 has tests at each layer; user acceptance is
   checked against the story's criteria.

## 6. Teaching points

- The **test pyramid** is a cost decision: fast cheap tests at the base, slow expensive tests at the
  tip, each layer catching a different class of bug.
- **Traceability** makes impact analysis and audit trivial: requirement to test to pipeline stage.
- **Independent gates** (reviewer is not the author) are the same principle as code review and
  separation of duties.
- **Human checkpoints** sit where judgment matters: *is this the right product?* and *is this the
  right design?* Automation checks consistency; only people confirm intent.
- **Everything scripted** means a student can rebuild the whole project from the repo.

## 7. Current status

- Phase 1 Prepare: complete.
- Phase 2 Define: the ID allocation above is decided, but the FR and US files are not written yet, and
  NFR-001 to NFR-004 exist only as unreviewed drafts.
- Phases 3 to 7: not started as phases. ADR-001 to ADR-003 already record the decisions behind the
  solution layout, the merge gate and the test report.

See [plan.md](plan.md) for the order of the work.
