# To do

We work from top to bottom, one item at a time. Claude reports after each one.
Jira holds the details and the official status; this is the short list.

**You** = Steeves, **Claude** = Claude Code.

## Now: get the pipeline running

- [x] Visual Studio Code ready for C# (.NET 10 SDK, C# Doctor green)
- [x] **You:** run the C# tests on your PC (10 of 10 pass)
- [x] **You:** review and merge [pull request 1](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/1), the process (SCRUM-36)
- [x] **You:** review and merge [pull request 2](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/2), the C# solution (SCRUM-40)
- [x] **Claude:** move SCRUM-36 and SCRUM-40 to Terminé
- [x] **Claude:** update pull request 3 to match `main` and fix its conflict
- [x] **You:** do the one-time GitHub setup in [install.md](install.md#one-time-setup)
- [x] **You:** re-run the failed jobs on [pull request 3](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/3), approve it, and merge it (SCRUM-12)
- [x] **You:** review and merge [pull request 4](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/4), `install.md` and the README (SCRUM-41)

## Next: see the tests

- [x] **Claude:** setup script, shared Node version and VS Code tasks (SCRUM-45)
- [x] **You:** install Node 22, try Setup and Test on your PC, then review and merge the pull request (SCRUM-45)
- [ ] **You:** close Sprint 0 and start Sprint 1 in Jira
- [x] **Claude:** add Allure Report for all three test tools, with the pyramid layers and links to Jira (SCRUM-42)
- [x] **You:** run the tests and the report on your PC (SCRUM-42)
- [x] **You:** turn on GitHub Pages for the published report (SCRUM-42)
- [x] **You:** review and merge the Allure pull request (SCRUM-42)
- [x] **Claude:** update all documents (SCRUM-47)
- [x] **You:** review and merge the documentation pull request (SCRUM-47)
- [ ] **Claude:** let the AI review look up current library docs with Context7 (SCRUM-44)

## Now: coverage

Order and details: [coverage_improvement_plan.md](coverage_improvement_plan.md). COV-n becomes a real Jira key once you approve the plan.

- [x] **Claude:** write the coverage plan (SCRUM-48)
- [ ] **You:** review the plan, answer its 4 open decisions, and merge the pull request (SCRUM-48)
- [ ] **Claude:** create the epic and the tickets in Jira, and update SCRUM-30, 37 and 39
- [ ] **Claude:** readable code coverage and the 80% gate (SCRUM-30)
- [ ] **Claude:** requirements catalogue and its check (COV-1)

## Then: requirements and design

- [ ] **Claude:** fill the catalogue and write the requirements, one epic at a time (SCRUM-37)
- [ ] **You:** sign off the requirements (SCRUM-37)
- [ ] **Claude:** functional coverage: matching, calculation and gates (SCRUM-39)
- [ ] **Claude:** functional coverage on the published report (COV-2)
- [ ] **Claude:** write the design documents (SCRUM-38)
- [ ] **You:** sign off the design (SCRUM-38)

## After that: the first real feature, tests first

- [ ] EF Core, SQL Server and Docker Compose (SCRUM-11)
- [ ] Database tables (SCRUM-14)
- [ ] Create an appointment (SCRUM-15)
- [ ] List appointments (SCRUM-16)
- [ ] API integration tests on a real SQL Server (SCRUM-31)
- [ ] Mutation testing on the business rules, C# and TypeScript (COV-5)
- [ ] Deployment pipeline (SCRUM-34)

## Later: requirements straight from the sources

- [ ] Read the sources in [business_rules_sources_list.md](business_rules_sources_list.md), starting with Jira (COV-3)
- [ ] AI agent chooses the sources and proposes the missing requirements, you approve (COV-4)
- [ ] Warn when a source changes an approved requirement (COV-6)
- [ ] AI review checks that a test proves what it claims (COV-7)
- [ ] Add another type of source: URL, PDF, SharePoint (COV-8)
- [ ] UI tests start signed in through the API; only the sign-in page test uses the real form (SCRUM-43, needs SCRUM-28)

## Your decisions

- [x] Sources: no Confluence, a sources list with Jira only
- [ ] The 4 open decisions in the coverage plan: public text, Jira credential, assertion library, 100% rule per story
- [ ] Where should staging and production be hosted? Needed for SCRUM-34.
- [ ] Move from Node 22 to Node 24? Support for Node 22 ends in April 2027.

## Housekeeping

- [ ] **Claude:** make the CVE scan fail when NuGet cannot be reached (found by the AI review)
- [x] **Claude:** reword SCRUM-11, SCRUM-14 and SCRUM-34, which still mention EF Core migrations instead of the database project
- [x] **Claude:** refresh `plan.md`, which still describes the first layout and .NET 8
