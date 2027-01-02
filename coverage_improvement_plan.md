# Coverage improvement plan

Status: approved by the owner on 2027-01-01 ([SCRUM-48](https://steevessaillant.atlassian.net/browse/SCRUM-48)).
All tickets listed here exist in Jira, which holds their official text and status.

**Decision of the owner, 2027-01-02: functional coverage is 100%.** Every rule of a finished story is
proven. The method is in [methodology.md](methodology.md).

## 1. The goal

Every feature and user story has a complete list of functional requirements, taken from the sources
in [business_rules_sources_list.md](business_rules_sources_list.md), and the pipeline shows which ones are **proven by a passing test**.

Two kinds of coverage answer two different questions:

| | Code coverage | Functional coverage |
|---|---|---|
| Question | Which lines did the tests run? | Which promised behaviours are proven? |
| Measured against | The code | The requirements |
| What it misses | A behaviour nobody built | Code that no requirement asked for |
| Role here | Supporting measure | **The one that matters** |

**Where we are on 2027-01-01:**

| Measure | Today |
|---|---|
| C# line coverage, integration tests | 100% (18 of 18 lines) |
| Product acceptance criteria proven by a test | **0 of 57**, in 19 stories |

The app does nothing useful yet, and code coverage says 100%. That is why it cannot be the main
measure.

## 2. How it works

```mermaid
flowchart LR
    L[Sources list] --> A[AI agent<br/>chooses the sources]
    A <--> J[Jira]
    A <-.-> O[Later: URL, PDF,<br/>SharePoint, other]
    A --> P[Proposed<br/>requirements]
    P --> H{Owner approves<br/>the pull request}
    H --> K[(Requirements<br/>catalogue)]
    T[Tests, tagged with<br/>requirement IDs] --> M[Match]
    K --> M
    M --> R[Functional coverage<br/>report and gate]
```

AI only **proposes** requirements, and a person approves them. Coverage itself is calculated by a
plain script, so the same input always gives the same result.

### The sources

[business_rules_sources_list.md](business_rules_sources_list.md) lists every place where business
rules are written. Jira is the only one for now. A URL, a PDF or a SharePoint site is one more entry.

- **The agent decides where to look.** It matches its question with the topics each source covers, and
  reports which sources it used or skipped, and why.
- **A reader fetches the text**, one reader per type of source. The agent never sees a credential.
- **A rule found outside Jira still needs a story.** If none fits, the agent asks the owner instead of
  creating one.

### The catalogue

One file in the repository, `docs/requirements/catalogue.yml`, lists every requirement:

```yaml
- id: SCRUM-15-AC2
  story: SCRUM-15
  feature: FR-004
  text: An appointment without a title is refused with 400 and problem details
  layers: [unit, integration]
  verify: test            # test, or review for what a test cannot prove
  status: approved        # proposed, approved or retired
  source: SRC-001         # from business_rules_sources_list.md
  source_ref: SCRUM-15, criterion 2
  quote: 'Validation: title required, ...'   # the source's exact words, to see later if they changed
```

- **One behaviour per requirement.** A Jira criterion that holds several rules is split. "Title
  required, end after start, resource exists" becomes three requirements.
- **IDs never change and are never reused.** They are given once, not worked out from the position in
  the Jira list, so reordering a story cannot move a test to the wrong requirement.
- **Nothing is invented.** Each requirement quotes its source. What the source does not say becomes
  an open question.

The fields and rules are in [ADR-005](docs/design/adrs/ADR-005-requirements-catalogue.md).

### The link from a test

Each test names the requirements it proves, next to the Allure labels it already has:

| Tool | Tag |
|---|---|
| xUnit | `[AllureLabel("covers", "SCRUM-15-AC2")]` |
| Vitest, Playwright | `label('covers', 'SCRUM-15-AC2')` |

The Allure results already hold every test's layer and outcome, so one script can read all three tools.

### The rules

| State | Meaning |
|---|---|
| **Proven** | Every required layer has a test for it, and all its tests pass |
| **Partial** | Its tests pass, but a required layer has none |
| **Failing** | At least one of its tests fails |
| **Not tested** | No test, or only skipped tests |
| **Changed** | The source text changed after approval |

Which state wins when a requirement is both changed and failing is settled in SCRUM-55.

Functional coverage = proven ÷ approved requirements with `verify: test`, per story, feature and epic.
Requirements with `verify: review` are listed separately and never counted as proven by a test.
**The target is 100% for every finished story.** Only "proven" counts: "partial" does not.

## 3. The gates

| Gate | Blocks a pull request when | Ticket |
|---|---|---|
| Functional, per story: 100% | A requirement of the story being completed is not proven | SCRUM-39 |
| Functional, no step back | A requirement proven on `main` no longer is | SCRUM-39 |
| Links | A test names an ID that is not in the catalogue | SCRUM-39 |
| Code | Line coverage of Domain and Application, or of the web app's logic, is under 80% | SCRUM-30 |
| Mutation | The mutation score of changed business rules is under the threshold | SCRUM-54 |

The stories that are not built yet are **shown apart, and never block**.

### Mutation testing, where it is needed

A mutation tool changes the code on purpose, for example `<` into `<=`, and checks that a test fails.
It finds tests that run a line without checking the result.

| Code | Mutation testing | Why |
|---|---|---|
| `Scheduler.Domain`, `Scheduler.Application` | Yes | Business rules: overlap, recurrence, time zones |
| Web app logic (validation, dates, state) | Yes | Same kind of rules, in TypeScript |
| API wiring, Infrastructure, database, UI markup, E2E | No | Slow, and integration and E2E tests check these better |

- **Tools:** Stryker.NET for C# and StrykerJS for TypeScript.
- **When:** changed files on each pull request, and everything weekly on `main`.
- **Threshold:** measured first on real code, then set. It starts as a report, not a gate.

It also protects functional coverage: a test can carry the right tag and still check nothing.

## 4. Jira tickets

The new tickets are in the epic **E8, "Functional coverage"** (SCRUM-49).

### Existing tickets, changed

| Ticket | Change | Points |
|---|---|---|
| SCRUM-30 (built) | Add: readable code coverage report for C# and TypeScript in every run; gate proven with a planted gap | 3 → 5 |
| SCRUM-37 | Add: the catalogue is filled and signed off, for the first feature only. Each FR and US points to its catalogue IDs. The rest is in SCRUM-97 | none → 3 |
| SCRUM-39 | Reword: tests point to catalogue IDs instead of FR numbers; calculates functional coverage and applies its three gates. Keeps the 70/20/10 check. Moves to E8 | none → 5 |

### New tickets

| ID | Story | Points | Needs |
|---|---|---|---|
| SCRUM-50 | As a test architect, I want one requirements catalogue so that every test can point to an exact behaviour | 3 | none |
| SCRUM-51 | As a product owner, I want a separate Allure report for functional coverage so that I can see which requirements are proven | 3 | SCRUM-39 |
| SCRUM-52 | As a product owner, I want the listed sources read automatically, starting with Jira, so that the catalogue follows the business rules | 5 | SCRUM-50 |
| SCRUM-53 | As a product owner, I want an AI agent to choose the sources and propose the missing requirements so that I only review and approve | 5 | SCRUM-52 |
| SCRUM-54 | As a developer, I want mutation testing on the business rules so that weak tests are found | 5 | SCRUM-30, first business rule |
| SCRUM-55 | As a product owner, I want a warning when a source changes an approved requirement so that no test is silently out of date | 3 | SCRUM-52 |
| SCRUM-56 | As a reviewer, I want a second AI to check that each acceptance criterion is really proven by its test and met by the code | 3 | SCRUM-39 |
| SCRUM-57 | As a product owner, I want to add another type of source, such as a URL or a PDF, so that rules written outside Jira are covered | 5 | SCRUM-53, a real source to add |

**Acceptance criteria**

- **SCRUM-50:** the format is documented and recorded in ADR-005; a script rejects duplicate or reused
  IDs, missing sources and unknown features; it runs in CI; SCRUM-15 and SCRUM-18 are entered as
  examples.
- **SCRUM-51:** a second Allure report on GitHub Pages, with the count and percentage proven per epic
  and per story, and each requirement's state, tests and Jira link, untested ones included; each pull
  request shows the result for its own story.
- **SCRUM-52:** a script checks that every entry of the sources list is complete and has a known type;
  the Jira reader uses a read-only credential; the same Jira content gives the same file; no names or
  email addresses are saved; it runs on demand and weekly.
- **SCRUM-53:** the agent uses only active sources from the list and reports which it used and why;
  proposals arrive as a pull request, each quoting its source; gaps and conflicts are listed as
  questions; existing IDs are untouched; text in a source cannot make the agent do anything else, and
  the agent has no access to secrets other than its own.
- **SCRUM-54:** C# and TypeScript business rules are covered; changed files run on pull requests and
  everything runs weekly; a planted weak test is caught; the threshold is recorded in an ADR.
- **SCRUM-55:** a changed or deleted criterion marks its requirement "Changed" and names the tests to
  check.
- **SCRUM-56:** a different model from the builder's sees only the requirement, its tests and the
  code; "not proven" blocks the merge; a planted test with the right tag and no real check is reported.
- **SCRUM-57:** one new type of source works by adding its reader and one entry in the list; the agent
  itself does not change; the `publish` setting is respected.

Total: 32 points of new tickets, and 13 for the three existing ones.

## 5. Order and planned commits

One row is one branch and one pull request. Commit messages start with the ticket's key.

| # | Ticket | Planned commits |
|---|---|---|
| 1 | SCRUM-30 | unit test standards and libraries · readable C# and TypeScript coverage report · 80% gate, with its proof |
| 2 | SCRUM-50 | ADR-005 · catalogue format and check · first two stories · check in CI |
| 3 | SCRUM-37 | catalogue and FR, NFR, US documents for the first feature · review and sign-off |
| 4 | SCRUM-39 | `covers` label on the existing tests · functional coverage script and its own tests · gates in CI |
| 5 | SCRUM-51 | functional coverage report · summary on each pull request · published next to the test report |
| 6 | SCRUM-31, 32, 33 | the base of the integration, component and end-to-end tests |
| 6b | SCRUM-14, 15, 16 | the first slices, from the screen to the database, tests first, each test naming its requirement |
| 7 | SCRUM-54 | Stryker.NET · StrykerJS · pull request and weekly runs · threshold and ADR |
| 8 | SCRUM-52 | check of the sources list · Jira reader · workflow · `install.md` setup |
| 9 | SCRUM-53 | agent that chooses sources · proposals as a pull request · injection test |
| 10 | SCRUM-55 | change detection · report state |
| 11 | SCRUM-56 | review prompt · planted test |
| 12 | SCRUM-57 | reader for the new type · its entry in the list |

The design phase (SCRUM-38) and its sign-off still come before step 6. SCRUM-11 (database) also comes
before step 6.

**First visible result:** after step 5, the published page shows functional coverage at 0% of the
product requirements. From step 6b on, it rises with each feature.

## 6. Decisions

All taken by the owner on 2027-01-01.

1. **Sources.** No Confluence support for now. The agent uses the sources list, with Jira as the only
   source.
2. **Public text.** The repository and the report are public, so the imported Jira text becomes public
   too. Accepted. The stories are checked for private data before the first import (SCRUM-52).
3. **Jira credential.** A read-only Atlassian token, stored as a GitHub secret, is created when SCRUM-52
   starts.
4. **Assertion library.** AwesomeAssertions, which is free. FluentAssertions 8 is paid for commercial
   use, and students may reuse this at work.
5. **The 100% rule.** A story cannot be finished with an unproven requirement. Confirmed on 2027-01-02:
   no lower percentage is accepted.
   `verify: review` is the visible exception.

## 7. Still to check

- Stryker.NET on this project's .NET 10 version: its documentation does not name it (SCRUM-54).
- Which Atlassian token scopes are enough: reports differ (SCRUM-52).
- Checks do not start by themselves on a pull request opened with the default GitHub Actions token;
  SCRUM-53 must find the right way.

## 8. Sources

- Code coverage and mutation testing: [Google Testing Blog](https://testing.googleblog.com/2020/08/code-coverage-best-practices.html), [Practical Mutation Testing at Scale](https://arxiv.org/pdf/2102.11378)
- Requirements coverage and traceability: [TestRail](https://www.testrail.com/blog/test-coverage-traceability/), [itemis](https://www.itemis.com/en/glossary/requirements-coverage/), [BrowserStack](https://www.browserstack.com/guide/mapping-requirements-to-test-cases-in-jira)
- AI-written test cases need human review: [Thoughtworks](https://www.thoughtworks.com/en-us/insights/blog/generative-ai/AI-generated-test-cases-from-user-stories-an-experimental-research-study)
- Atlassian tokens: [service accounts](https://support.atlassian.com/user-management/docs/manage-api-tokens-for-service-accounts/)
- Stryker.NET: [NuGet](https://www.nuget.org/packages/dotnet-stryker)
