---
id: "NFR-001"
title: "Testability: layered automated test pyramid (70/20/10)"
type: "nonfunctional"
category: "quality"
focus_track: "quality"
priority: "P0"
status: "approved"
version: "1.0"
created: "2027-01-01"
author: "requirement-author-agent"
reviewer: "requirement-reviewer-agent"
source_files: ["docs/requirements/jira-backlog-snapshot.md", "CLAUDE.md", "notes.md"]
test_files: []
verification_method: "ci-matrix"
---

# NFR-001: Testability: layered automated test pyramid

ISO/IEC 25010 characteristic: Maintainability / Testability. Jira: SCRUM-30, SCRUM-31, SCRUM-32, SCRUM-33 (epic E6, SCRUM-10).

## Rationale
This is a teaching project for test automation (`notes.md`). The scheduler is only a vehicle; the test pyramid is the primary deliverable.

## Requirements
1. The automated test mix SHALL be approximately 70% unit, 20% integration, 10% end-to-end (ratio is a target, not a hard gate). The mix SHALL be documented.
2. Unit layer (SCRUM-30): xUnit + FluentAssertions + NSubstitute for C#, Vitest for TypeScript. Unit tests SHALL perform no I/O.
3. API integration layer (SCRUM-31): WebApplicationFactory + Testcontainers (real SQL Server). Each endpoint SHALL have happy-path, validation-error, 404 and 409 cases where applicable. The database SHALL be reset between tests.
4. Component layer (SCRUM-32): Testing Library + Vitest + MSW; forms, calendar, error and empty states; queries by role/label.
5. E2E layer (SCRUM-33): Playwright, 5-8 critical journeys (sign in, create, edit, cancel, double-booking rejected, recurring series), run against the docker compose stack; traces only on failure; no retries; condition-based waits (no fixed sleeps).

## Current status
PLANNED. Only an empty placeholder xunit test exists; Vitest has no config, `test` script or test files (it currently exits 1); MSW, Testcontainers, FluentAssertions, NSubstitute and Playwright are not present (`CLAUDE.md`, "Planned, not yet present").

## Verification
CI runs each layer (see NFR-002). Related: FR-003 (test-suites).

## Open questions
- None specific beyond those in NFR-002 (coverage gate scope).
