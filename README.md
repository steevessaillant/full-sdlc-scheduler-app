# full-sdlc-scheduler-app

An appointment scheduler (React + TypeScript, C# ASP.NET Core API on .NET 10, SQL Server) built as a
**teaching project for test automation**. The app is only a vehicle: the emphasis is the
test pyramid and the CI/CD pipeline (GitHub Actions). See [notes.md](notes.md).

## Start here

[install.md](install.md) explains how to run the project on Windows and how the pipeline runs on GitHub.

Latest results on `main`: [test report](https://steevessaillant.github.io/full-sdlc-scheduler-app/) and
[code coverage](https://steevessaillant.github.io/full-sdlc-scheduler-app/coverage/).

## Documentation

| Document | What it covers |
|---|---|
| [install.md](install.md) | Windows installation, GitHub runs and their setup |
| [notes.md](notes.md) | What this project teaches |
| [sdlc-description.md](sdlc-description.md) | How we work: Jira, pull requests, review, definition of done |
| [agentic-sdlc_sdlc_explained.md](agentic-sdlc_sdlc_explained.md) | The SDLC phases, and how requirements map to epics, stories and tests |
| [docs/unit-test-standards.md](docs/unit-test-standards.md) | How we write unit tests, and the code coverage gate |
| [plan.md](plan.md) | Current plan |
| [todo.md](todo.md) | Short checklist of what is done and what comes next |
| [coverage_improvement_plan.md](coverage_improvement_plan.md) | Plan for code coverage, functional coverage and mutation testing |
| [business_rules_sources_list.md](business_rules_sources_list.md) | Where the business rules are written, for people and for the AI agent |
| [Jira backlog snapshot](docs/requirements/jira-backlog-snapshot.md) | Epics and stories |
| [CLAUDE.md](CLAUDE.md) | Instructions for Claude Code |

**Design decisions**

- [ADR-001: Layered, multi-project solution](docs/design/adrs/ADR-001-layered-solution.md)
- [ADR-002: Merge gate](docs/design/adrs/ADR-002-merge-gate.md)
- [ADR-003: Test report](docs/design/adrs/ADR-003-test-report.md)

**Non-functional requirements (drafts, not reviewed yet)**

- [NFR-001: Testability and the test pyramid](docs/requirements/nonfunctional/NFR-001-testability-test-pyramid.md)
- [NFR-002: CI quality gates](docs/requirements/nonfunctional/NFR-002-ci-quality-gates.md)
- [NFR-003: Reproducibility](docs/requirements/nonfunctional/NFR-003-reproducibility-scripted.md)
- [NFR-004: Security and isolation](docs/requirements/nonfunctional/NFR-004-security-auth-isolation.md)

## Solution layout

```
Scheduler.sln
src/
  Scheduler.Domain            business rules
  Scheduler.Application       use cases
  Scheduler.Infrastructure    database access, email
  Scheduler.Contracts         API request and response types
  Scheduler.Api               HTTP API
  Scheduler.Worker            background jobs
  Scheduler.Database          SQL Server schema (.dacpac)
  scheduler-web               React + TypeScript
tests/
  Scheduler.Domain.UnitTests
  Scheduler.Application.UnitTests
  Scheduler.ArchitectureTests
  Scheduler.Api.IntegrationTests
  e2e                         Playwright + TypeScript
  report                      Allure Report settings
```

## Scripts

Everything in this repository can be recreated or run from a script:

| Script | What it does |
|---|---|
| `scripts/setup.ps1` | Checks the tools and installs the packages on Windows |
| `scripts/scaffold.sh` | Recreates the solution layout |
| `scripts/build.sh` | Builds and lints everything |
| `scripts/test.sh` | Runs the tests in pyramid order |
| `scripts/report.sh` | Builds and opens one report for all test layers |
| `scripts/coverage.sh` | Builds and opens the code coverage report, or checks the 80% gate |
| `scripts/prove-coverage-gate.sh` | Proves that the coverage gate stops untested code |
| `scripts/security-scan.sh` | Scans the packages for known vulnerabilities |
| `scripts/configure-github.sh` | Applies the GitHub settings (admin only) |
