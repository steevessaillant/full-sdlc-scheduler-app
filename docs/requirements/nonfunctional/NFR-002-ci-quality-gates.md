---
id: "NFR-002"
title: "CI quality gates on GitHub Actions"
type: "nonfunctional"
category: "quality"
focus_track: "quality"
priority: "P0"
status: "draft"
version: "1.0"
created: "2027-01-01"
author: "requirement-author-agent"
reviewer: ""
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
PARTIAL. Requirements 1, 2, 5 and 6 are met (SCRUM-12, ADR-002); `scripts/configure-github.sh` recreates the branch rules. Requirement 4 is met for test results; coverage is collected and uploaded as raw data, without a readable report. Requirement 3, the 80% gate, is not built yet (SCRUM-30).

## Open questions
- Which projects/namespaces count as "domain/services" for the 80% gate, and is it a per-stack or combined figure (C# and TypeScript)?
- No CI duration target is set; none is invented here.
