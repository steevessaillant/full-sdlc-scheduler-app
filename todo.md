# To do

We work from top to bottom, one item at a time. Claude reports after each one.
Jira holds the details and the official status; this is the short list.

**You** = Steeves, **Claude** = Claude Code, **Pipeline** = AI on GitHub Actions.

**Rules:** one pull request per story. Every story has an assignee and an "Update docs" subtask, and a
ticket is not closed while a subtask is open. A bug is created in Jira before it is fixed
([bugs.md](bugs.md)). How a ticket is written and proven is in [methodology.md](methodology.md).

## The goal

You start the pipeline with one command, `run-full-cicd.sh`, when you want. It takes the story you
choose, or the next one in Jira. If the story is clear enough, AI builds it, proves each acceptance
criterion with a test, and opens a pull request. If not, it asks its questions in Jira.
You approve every merge.

This is how we test functional coverage: one story at a time, **100%** proven. We keep it simple, to learn.

## 1. Now

Next, in this order. Stories that others depend on come first:

- [ ] **You:** look at the functional coverage of SCRUM-11: the **Acceptance criteria** table in
      [pull request 15](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/15)
- [x] **Claude:** free method coverage in the code coverage report, with Istanbul (SCRUM-134)
- [x] **Claude:** Jira reorganised into features and vertical slices, and [methodology.md](methodology.md) (SCRUM-140)
- [x] **Claude:** page of the [open questions](https://steevessaillant.github.io/full-sdlc-scheduler-app/questions/) on GitHub Pages (SCRUM-145)
- [ ] **You:** answer the questions of that page, in Jira. SCRUM-15 first
- [x] **Claude:** plan for functional tests in Gherkin, and its step 1: the tools and the
      [Cucumber report](https://steevessaillant.github.io/full-sdlc-scheduler-app/cucumber/) (SCRUM-147, [plan](gherkin-cucumber.md))
- [ ] **Claude:** specify SCRUM-15 with the method, steps 1 to 8: rules, examples in Gherkin, questions (SCRUM-37)
- [ ] **You:** answer the questions and approve SCRUM-15. Then Claude does SCRUM-14 and 16 the same way
- [ ] **You:** decide if we keep Gherkin
- [ ] **Claude:** script that copies the Gherkin from Jira, and the check that AI did not change it (ticket to create)
- [ ] **Claude:** functional coverage: link tests to requirements, calculate, block the merge under 100% (SCRUM-39)
- [ ] **Claude:** separate Allure report for functional coverage, per epic, story and requirement, on
      GitHub Pages, and its link in the README (SCRUM-51)
- [ ] **Claude:** design of the first feature (SCRUM-38), then **you** sign it off
- [ ] **Claude:** base of the integration, component and end-to-end tests (SCRUM-31, 32 and 33): the first
      slice needs every layer
- [ ] **Pipeline:** see the appointments in a list (SCRUM-14), **the first functional story**
- [ ] **Pipeline:** book with a simple form (SCRUM-15)
- [ ] **Claude:** code review skill for the AI review, kept only if it finds more planted bugs (SCRUM-130)
- [ ] **Pipeline:** choose the dates of the list (SCRUM-16)
- [ ] **Claude:** fix what the first run showed, each with its Jira bug first:
  - every database test starts its own SQL Server, which is slow
  - Jira formatting such as `{{install.md}}` shows in the criteria table

For each **Pipeline** story: you start it with **Build a story** and answer its questions in Jira. Claude shows
you the functional coverage table here before you merge.

Finished:

- [x] **You:** give the go for this list
- [x] **Claude:** reshape the work in Jira: first feature only, epic "One-command pipeline" (SCRUM-96)
- [x] **Claude:** assign every Jira issue to you, finished ones included
- [x] **Claude:** `run-full-cicd.sh` and the GitHub Actions workflow it starts (SCRUM-102)
- [x] **Claude:** bug in `prove-coverage-gate.sh`, and [how AI fixes bugs](how_to_ai_fix_bugs.md) (SCRUM-118)
- [x] **Claude:** the setup checks the Jira email and token before it stores them (SCRUM-127)
- [x] **You:** store a Jira email and token that Jira accepts
- [x] **Claude:** start the pipeline for SCRUM-11, and post the answers that you approved in Jira
- [x] **You:** merge the pull requests of SCRUM-113, 102, 118, 127 and 11
- [x] **Claude:** requirements catalogue and its check (SCRUM-50)
- [x] **You:** merge the pull request of SCRUM-50
- [x] **Claude:** list of all user stories, by epic ([user_stories.md](user_stories.md))

## 2. Sprint 1: coverage

Details: [coverage_improvement_plan.md](coverage_improvement_plan.md).

- [x] **Claude:** readable code coverage and the 80% gate (SCRUM-30)
- [x] **You:** review and merge the pull request (SCRUM-30)
- [x] **Claude:** requirements catalogue (SCRUM-50)
- The rest, SCRUM-37, 39 and 51, is in section 1

## 3. Sprint 1: the first feature, tests first

See and book appointments, from the screen to the database, one thin slice at a time.

- [x] **Pipeline:** EF Core, SQL Server and Docker Compose (SCRUM-11). Claude ran
      `scripts/compose-smoke.sh` once: it passed
- The design (SCRUM-38), the test bases (SCRUM-31, 32, 33) and the slices SCRUM-14, 15 and 16 are in section 1

## 4. Next: tools to review and release

- [ ] Mutation testing: plant bugs to check that the tests notice (SCRUM-54)
- [ ] The AI developer uses skills for the story check and the test design (SCRUM-131)
- [ ] Second AI reviewer (SCRUM-56)
- [ ] `review` command: see the scorecard, run one criterion's tests, try the app, approve or reject
      (SCRUM-103)
- [ ] Refactor `ci.yml` into a modular architecture: one reusable workflow per stage, shared setup steps
      (SCRUM-124)
- [ ] Deployment pipeline on GitHub only: images, temporary staging, approval, release (SCRUM-34)

## 5. Then: improve the one-command pipeline, only if needed

- [ ] Read the sources in [business_rules_sources_list.md](business_rules_sources_list.md), starting
      with Jira (SCRUM-52)
- [ ] AI agent proposes the missing requirements, you approve (SCRUM-53)
- [ ] Stricter check that a story can be built from A to Z (SCRUM-100)
- [ ] Two AI agents: one writes the tests, another writes the code (SCRUM-101)
- [ ] Warn when a source changes an approved requirement (SCRUM-55)

## 6. Later

- [ ] Requirements and design for the rest of the app (SCRUM-97 and 98)
- [ ] The 16 other app stories, built with the same command
- [ ] UI tests start already signed in (SCRUM-43, needs SCRUM-28)
- [ ] Demo data and one-command setup (SCRUM-13), logs and error handling (SCRUM-3)
- [ ] CVE scan fails when the vulnerability source cannot be reached (SCRUM-99)
- [ ] AI review looks up current library docs with Context7 (SCRUM-44)
- [ ] Other types of source: URL, PDF, SharePoint (SCRUM-57)
- [ ] Add Xray to Jira, to replace `bugs.md`
- [ ] The pipeline also fixes bugs in a pull request that is still open. Today this is done by hand
- [ ] Deploy to a cloud from a fork (SCRUM-94)
- [ ] Make this repository a base that others can fork for their own project: today its name, its Jira site and its
      Jira statuses are written in many files, and it has no licence (ticket to create)

## Your decisions

- [x] The 5 decisions in the coverage plan
- [x] Hosting: GitHub only for now, a cloud later from a fork
- [x] You approve every merge
- [x] You start the pipeline yourself, with one command. It does not run every 2 hours
- [x] First feature only, then the rest
- [x] One epic = one feature, one story = one slice from the screen to the database
- [x] Functional coverage is 100%
- [x] Second AI reviewer: another Claude model to start, as a setting we can change
- [ ] Move from Node 22 to Node 24? Support for Node 22 ends in April 2027.

## Done

| What | Jira | Pull request |
|---|---|---|
| App bootstrapping, Visual Studio Code ready for C# | SCRUM-35 | none |
| Process description | SCRUM-36 | [1](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/1) |
| C# solution, web app and test projects | SCRUM-40 | [2](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/2) |
| CI pipeline, quality gate, AI review, your approval | SCRUM-12 | [3](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/3) |
| `install.md` and the one-time GitHub setup | SCRUM-41 | [4](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/4) |
| Setup script, Node 22 and VS Code tasks | SCRUM-45 | [5](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/5) |
| Allure report on GitHub Pages | SCRUM-42 | [6](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/6) |
| All documents updated | SCRUM-47 | [7](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/7) |
| Coverage plan and list of sources | SCRUM-48 | [8](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/8) |
| Code coverage report and 80% gate | SCRUM-30 | [9](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/9) |
| Check on the shared test packages, you as the assignee | SCRUM-111 | [10](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/10) |
| Plan changed: one command instead of every 2 hours | SCRUM-113 | [11](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/11) |
| `run-full-cicd.sh`: AI builds one story and opens its pull request | SCRUM-102 | [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| Coverage gate check works with any amount of code, and how AI fixes bugs | SCRUM-118 | [13](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/13) |
| The setup checks the Jira email and token before it stores them | SCRUM-127 | [14](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/14) |
| EF Core, SQL Server and Docker Compose: the first story built by the pipeline | SCRUM-11 | [15](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/15) |
| Bug: a test of the pipeline scripts crashed at random | SCRUM-149 | [23](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/23) |
| Functional tests in Gherkin: the tools and the Cucumber report | SCRUM-147 | [22](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/22) |
| Page of the open questions in Jira | SCRUM-145 | [21](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/21) |
| Jira reorganised into features and vertical slices, and the method | SCRUM-140 | [20](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/20) |
| Bug: a Jira issue closes only when the pipeline on `main` has passed | SCRUM-138 | [19](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/19) |
| Rule: verify the result after every merge | SCRUM-136 | [18](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/18) |
| Method coverage in the code coverage report | SCRUM-134 | [17](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/17) |
| Requirements catalogue, glossary, list of user stories, links to the reports in the README | SCRUM-50 | [16](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/16) |
| Sprint 0 closed, Sprint 1 started, functional coverage epic and tickets created | SCRUM-49 | none |
