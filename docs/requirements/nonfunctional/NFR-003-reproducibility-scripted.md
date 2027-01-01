---
id: "NFR-003"
title: "Reproducibility: every artifact recreatable by a script"
type: "nonfunctional"
category: "quality"
focus_track: "quality"
priority: "P0"
status: "approved"
version: "1.0"
created: "2027-01-01"
author: "requirement-author-agent"
reviewer: "requirement-reviewer-agent"
source_files: ["CLAUDE.md", "notes.md", "scripts/scaffold.sh", "docs/requirements/jira-backlog-snapshot.md"]
test_files: []
verification_method: "code-review"
---

# NFR-003: Reproducibility (scripted)

ISO/IEC 25010 characteristic: Maintainability (modifiability), Portability (installability). Jira: SCRUM-11, SCRUM-13, SCRUM-34 (script recreates setup).

## Requirements
1. Everything created SHALL have a script that recreates it, stored in `/scripts` (CLAUDE.md hard rule). Scope: scaffold, database and migrations, seed data, pipeline, Docker, test runs.
2. Scripts SHALL be idempotent where practical (as `scaffold.sh` is).
3. One-command local setup SHALL exist (SCRUM-13); seed data SHALL NOT be applied in production configuration.

## Current status: PARTIAL
- Implemented: `scripts/scaffold.sh` is idempotent, creates `api/` (sln, webapi, xunit) and `web/` (Vite react-ts plus Vitest, jsdom, Testing Library) only if missing. Requires .NET SDK 8 and Node 20+.
- Gaps (PLANNED): scripts for database/migrations, seed data, pipeline, Docker/compose, and test runs do not exist. `scaffold.sh` does not pin the `npm create vite@latest` version, so the web skeleton is not fully deterministic over time.

## Open questions
- Should `scaffold.sh` pin tool/template versions for determinism?
