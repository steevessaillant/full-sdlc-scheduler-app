---
id: "NFR-002"
title: "CI quality gates on GitHub Actions"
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

# NFR-002: CI quality gates

ISO/IEC 25010 characteristic: Maintainability / Testability, Reliability. Jira: SCRUM-12, SCRUM-30. Related: FR-002 (ci-cd-pipelines), NFR-001.

## Requirements
1. CI SHALL be implemented with GitHub Actions only, in `.github/workflows/ci.yml` (SCRUM-12).
2. CI SHALL build, then run unit, integration, then Playwright E2E tests, in pyramid order, failing fast: a failing layer stops later layers.
3. CI SHALL fail when line coverage of domain/services code is below 80% (SCRUM-30).
4. CI SHALL publish test reports and coverage reports as artifacts.
5. Branch protection on `main` SHALL require CI to pass (SCRUM-12).
6. The pipeline definition SHALL be recreatable by a script in `/scripts` (NFR-003).

## Current status
PLANNED. `.github/workflows` does not exist. Coverage collection (`dotnet test --collect:"XPlat Code Coverage"`) has never been run.

## Documented tension (needs a decision)
`CLAUDE.md` says: for now push directly to `main`, no PRs. SCRUM-12 specifies CI on every PR and branch protection on `main`. These conflict: PR-triggered CI and required-check branch protection are not exercised if commits go straight to `main`. Until resolved, the CI workflow should also be considered for `push` to `main` triggers; this is a proposal, not an approved decision.

## Open questions
- Which projects/namespaces count as "domain/services" for the 80% gate, and is it a per-stack or combined figure (C# and TypeScript)?
- Resolution of the direct-push vs PR tension above.
- No CI duration target is set; none is invented here.
