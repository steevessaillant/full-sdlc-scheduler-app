# Notes: what this project is really about

**The scheduler application is not the point.** It is a vehicle.

The emphasis of this repository is **test automation and the CI/CD pipeline**. The app
(a small appointment scheduler: React + TypeScript front end, C# ASP.NET Core API, SQL
Server) exists only to give the tests and the pipeline something real, but simple, to
work on. This is a **teaching project for test automation**.

## What to study

1. **The test pyramid**
   - Many fast **unit tests** at the base (xUnit for C#, Vitest for TypeScript).
   - Fewer **integration tests** in the middle (API + real SQL Server via Testcontainers,
     React components with a mocked API).
   - A small number of **end-to-end tests** at the top (Playwright), covering only the
     critical user journeys.
   - Target mix: roughly 70% unit, 20% integration, 10% end-to-end.
2. **The CI pipeline** (GitHub Actions): every pull request builds the code and runs the
   test layers in pyramid order (unit, then integration, then E2E), failing fast and
   publishing one [Allure](docs/design/adrs/ADR-003-test-report.md) report
   with the pyramid and links to Jira. Security scans, an AI review and a human approval
   complete the [merge gate](docs/design/adrs/ADR-002-merge-gate.md).
3. **The CD pipeline** (GitHub Actions, planned in SCRUM-34): after CI passes on `main`, build versioned
   Docker images, start them with the database in a temporary staging environment, test them, and
   release the same images after a manual approval. Everything stays on GitHub, without a cloud
   account. The images can go to a cloud later, from a fork (SCRUM-94).
4. **Two kinds of coverage.** Code coverage shows which lines the tests ran, and blocks a merge under
   80% ([unit test standards](docs/unit-test-standards.md)). Functional coverage shows which
   requirements are proven, matters more, and must be 100% for every finished story
   ([methodology](methodology.md), [plan](coverage_improvement_plan.md)).
5. **The one-command pipeline** ([ADR-004](docs/design/adrs/ADR-004-one-command-pipeline.md)):
   `run-full-cicd.sh` starts it for one story. AI builds the story if it is clear enough, or asks
   questions in Jira. The pull request shows which test proves each acceptance criterion, and a
   person approves every merge.
6. **Repeatability:** everything is created by a script, so the whole project can be
   rebuilt from the repository (see `scripts/`).

## How to read the repo

- Treat the application code as deliberately ordinary. Do not judge the project by its
  features; judge it by how it is tested and delivered.
- The Jira backlog (project SCRUM) drives the work in Scrum sprints. Sprint 1 builds the
  first feature, tests first, with the CI pipeline and both kinds of coverage.
- The SDLC artifacts (requirements, design, ADRs, plans) live under `docs/`.
