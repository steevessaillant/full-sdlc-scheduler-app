---
id: "ADR-003"
title: "One test report for every layer: Allure Report 3"
status: "proposed"
date: "2027-01-01"
focus_track: "testing"
supersedes: ""
superseded_by: ""
---

# ADR-003: One test report for every layer: Allure Report 3

## Status
Proposed. Accepted when the SCRUM-42 pull request is merged.

## Context
xUnit, Vitest and Playwright each have their own output, so nobody can see the whole test
pyramid in one place. Students also need to see which Jira story each test covers.

## Options
| Option | For | Against |
|---|---|---|
| **Allure Report 3** | Adapters for all three tools, a test pyramid chart, Jira links, history, static HTML | One more package per test tool |
| Playwright HTML report | Already there | Playwright tests only |
| ReportPortal | Rich analysis across teams | A server and database to run |

## Decision
We will use Allure Report 3 (open source, Apache-2.0).

- Every test tool writes to `TestResults/allure-results`. `scripts/test.sh` labels each test with
  its layer: `unit`, `integration` or `e2e`.
- Tests state their epic, feature and story, and link to their Jira issue.
- `scripts/report.sh` builds the report as one HTML file, both locally and in the pipeline.
- Each pipeline run offers the report as a download. Runs on `main` publish it to GitHub Pages.
- The history is stored with the published report, because GitHub deletes caches that are unused for a week.

## Consequences
- The published report is public: test names, data and error messages must contain nothing private.
- The report is built even when tests fail. A later layer that did not run is missing from it.
- The quality gate fails if the report cannot be built.
- Allure adds a Google Analytics tag with no option to disable it. `scripts/report.sh` removes it.
- Tests without an epic, feature or story still appear, under their layer.
