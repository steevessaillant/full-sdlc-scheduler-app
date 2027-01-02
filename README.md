# full-sdlc-scheduler-app

An appointment scheduler (React + TypeScript, C# ASP.NET Core API on .NET 10, SQL Server) built as a
**teaching project for test automation**. The app is only a vehicle: the emphasis is the
test pyramid and the CI/CD pipeline (GitHub Actions). See [notes.md](notes.md).

## Start here

[install.md](install.md) explains how to run the project on Windows and how the pipeline runs on GitHub.

To have AI build a Jira story and open its pull request, run
[`./scripts/run-full-cicd.sh SCRUM-15`](install.md#build-a-story-with-one-command).

**How we work:** [methodology.md](methodology.md) explains how a need becomes a ticket, then code that is
proven to do what the ticket says: one epic is one feature, one story is one slice from the screen to the
database, and functional coverage is 100%.

## Documentation

### Reports (GitHub Pages)

Updated after every merge to `main` and after every **Build a story**:

| Report | What it shows | Link |
|---|---|---|
| Tests | Every test of every layer, in one Allure report. The pyramid is under **Report > Graphs** | [Open the test report](https://steevessaillant.github.io/full-sdlc-scheduler-app/) |
| Scenarios (Cucumber) | The Gherkin text of the functional tests, with the result of each line, for the API and the browser | [Open the Cucumber report](https://steevessaillant.github.io/full-sdlc-scheduler-app/cucumber/) |
| Code coverage | Which lines, branches and methods of C# and TypeScript the tests run | [Open the coverage report](https://steevessaillant.github.io/full-sdlc-scheduler-app/coverage/) |
| Open questions | The Jira tickets that wait for an answer from the owner | [Open the questions](https://steevessaillant.github.io/full-sdlc-scheduler-app/questions/) |
| Functional coverage | Which requirements are proven by a test, per epic and story | Not built yet (SCRUM-51). For one story, see the **Acceptance criteria** table in its pull request |

**Build a story:** when a ticket has no open question left, open [Build a story](https://github.com/steevessaillant/full-sdlc-scheduler-app/actions/workflows/ai-developer.yml),
click **Run workflow** and type its Jira key, such as `SCRUM-15`. Only people who can write to this repository can start it.

### Documents

| Document | What it covers |
|---|---|
| [install.md](install.md) | Windows installation, GitHub runs and their setup |
| [notes.md](notes.md) | What this project teaches |
| [gherkin-cucumber.md](gherkin-cucumber.md) | The plan for functional tests in Gherkin, and its steps |
| [methodology.md](methodology.md) | How a ticket is written, when it is ready, and how the pipeline proves it |
| [sdlc-description.md](sdlc-description.md) | How we work: Jira, pull requests, review, definition of done |
| [agentic-sdlc_sdlc_explained.md](agentic-sdlc_sdlc_explained.md) | The SDLC phases, and how requirements map to epics, stories and tests |
| [docs/glossary.md](docs/glossary.md) | What ADR, FR, NFR, CI and every other acronym mean |
| [docs/unit-test-standards.md](docs/unit-test-standards.md) | How we write unit tests, and the code coverage gate |
| [plan.md](plan.md) | Current plan |
| [todo.md](todo.md) | Short checklist of what is done and what comes next |
| [user_stories.md](user_stories.md) | Every user story by epic: finished or not, functional or plumbing |
| [bugs.md](bugs.md) | Every bug, with its story and its fix |
| [how_to_ai_fix_bugs.md](how_to_ai_fix_bugs.md) | How a bug is created, gets into a sprint, and is fixed by AI |
| [coverage_improvement_plan.md](coverage_improvement_plan.md) | Plan for code coverage, functional coverage and mutation testing |
| [business_rules_sources_list.md](business_rules_sources_list.md) | Where the business rules are written, for people and for the AI agent |
| [Requirements catalogue](docs/requirements/catalogue.yml) | Every requirement, one behaviour each, with a permanent ID |
| [Jira backlog snapshot](docs/requirements/jira-backlog-snapshot.md) | Epics and stories |
| [CLAUDE.md](CLAUDE.md) | Instructions for Claude Code |

**Design decisions**

- [ADR-001: Layered, multi-project solution](docs/design/adrs/ADR-001-layered-solution.md)
- [ADR-002: Merge gate](docs/design/adrs/ADR-002-merge-gate.md)
- [ADR-003: Test report](docs/design/adrs/ADR-003-test-report.md)
- [ADR-004: One-command pipeline](docs/design/adrs/ADR-004-one-command-pipeline.md)
- [ADR-005: Requirements catalogue](docs/design/adrs/ADR-005-requirements-catalogue.md)
- [ADR-006: Code coverage report](docs/design/adrs/ADR-006-code-coverage-report.md)
- [ADR-007: Functional tests in Gherkin](docs/design/adrs/ADR-007-gherkin-functional-tests.md)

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
docker-compose.yml            database, API and web app (see install.md)
tests/
  Scheduler.Domain.UnitTests
  Scheduler.Application.UnitTests
  Scheduler.ArchitectureTests
  Scheduler.Api.IntegrationTests
  e2e                         Playwright + TypeScript
  scripts                     Tests of the pipeline scripts
  code-coverage               Code coverage report and gate
  requirements                Check of the requirements catalogue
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
| `scripts/compose-smoke.sh` | Starts the database, API and web app with `docker compose`, checks them, and removes them (needs Docker) |
| `scripts/report.sh` | Builds and opens one report for all test layers |
| `scripts/coverage.sh` | Builds and opens the code coverage report, or checks the 80% gate |
| `scripts/prove-coverage-gate.sh` | Proves that the coverage gate stops untested code |
| `scripts/check-requirements.sh` | Checks the requirements catalogue |
| `scripts/security-scan.sh` | Scans the packages for known vulnerabilities |
| `scripts/run-full-cicd.sh` | Starts the pipeline that builds one Jira story, and follows it |
| `scripts/close-merged-issue.sh` | Closes the Jira issue after a merge, if the pipeline passed (used by the pipeline) |
| `scripts/story-coverage.sh` | Shows which acceptance criteria of a story are proven by a test (used by the pipeline) |
| `scripts/protect-checks.sh` | Refuses a change by AI that weakens the checks (used by the pipeline) |
| `scripts/failed-tests.sh` | Lists the tests that failed in the last run (used by the pipeline) |
| `scripts/jira.sh` | Reads and updates Jira (used by the pipeline) |
| `scripts/configure-github.sh` | Applies the GitHub settings, and checks and stores the Jira token (admin only) |
