# Glossary

What the acronyms and terms of this project mean. Each group is in alphabetical order.

## What is an ADR?

**ADR = Architecture Decision Record.** A short document that records **one** important technical
decision and, above all, **why** it was made. Six months later, the code shows *what* was built. Only
the ADR still tells why the other options were refused.

Ours are in [docs/design/adrs](design/adrs). Each has the same parts:

| Part | Question it answers |
|---|---|
| Status | Is it `proposed`, `accepted`, or `superseded` by a newer one? |
| Context | What problem did we have? |
| Options | What could we have chosen, with the points for and against? |
| Decision | What did we choose? |
| Consequences | What becomes easier, and what becomes harder? |

- **Example:** [ADR-003](design/adrs/ADR-003-test-report.md) records why Allure was chosen over the
  Playwright report and ReportPortal.
- **When to write one:** when the choice is hard to reverse, or when someone will ask "why did you do that?".
- **Changing your mind:** keep the old ADR, write a new one, and mark the old one `superseded`.

## How the documents follow each other

```mermaid
flowchart LR
    E[Epic] --> US[US<br/>user story]
    US --> AC[AC<br/>acceptance criterion]
    AC --> R[Requirement<br/>SCRUM-15-AC2]
    R --> T[Test]
    FR[FR<br/>capability] --> R
    ADR[ADR<br/>decision] --> CODE[Code]
    T --> CODE
    CODE --> PR[PR] --> CI[CI] --> CD[CD]
```

## SDLC and requirements

| Term | Stands for | Meaning here |
|---|---|---|
| AC | Acceptance criterion | One condition that a story must meet to be accepted. In an ID, `SCRUM-15-AC2` is requirement 2 of SCRUM-15 |
| ADR | Architecture Decision Record | One technical decision and its reasons. See above |
| Catalogue | | [The list of every requirement](requirements/catalogue.yml), one behaviour each, with a permanent ID |
| BDD, ATDD | Behaviour-Driven Development, Acceptance Test-Driven Development | Writing concrete examples before the code, and turning them into tests. See [methodology.md](../methodology.md) |
| CS | Component Specification | How one part of the system is designed (`CS-001`) |
| DI | Data Item | How one data structure is designed (`DI-001`). In code, DI means Dependency Injection |
| FR | Functional Requirement | Something the system must **do** (`FR-005`: prevent double booking) |
| NFR | Non-Functional Requirement | A **quality** it must have, such as security or testability (`NFR-001`) |
| PLAN | | The steps that one development run follows (`PLAN-001`) |
| SDLC | Software Development Life Cycle | The whole path of software: Prepare, Define, Design, Develop, Verify, Release, Operate |
| Sign-off | | The owner's formal approval before the next phase starts |
| Specification by Example | | The method of this project: each rule has real examples, and they become the tests |
| SRC | Source | A place where business rules are written (`SRC-001` is Jira) |
| Traceability | | Being able to follow a need from its story to its requirement, test, code and release |
| US | User Story | A need seen by a user: "As a..., I want..., so that..." (`US-012`) |
| Verification, validation | Often written V&V | Verification: did we build it right? Validation: did we build the right thing? |

## Scrum and Jira

| Term | Meaning here |
|---|---|
| Backlog | Every story that is not finished, in order of priority |
| DoD | Definition of Done: what must be true before any ticket is closed. Ours is in [sdlc-description.md](../sdlc-description.md) |
| DoR | Definition of Ready: what must be true before a story can start. Ours is in [methodology.md](../methodology.md#5-definition-of-ready) |
| Epic | One feature, with its stories (`E2` is "Book and manage appointments"). Plumbing epics group technical work |
| Plumbing | Work that the project needs but no user sees, such as the pipeline. In [user_stories.md](../user_stories.md), `IsFunctional` is unchecked |
| SCRUM-15 | Ticket number 15 of the Jira project, whose key is `SCRUM` |
| Spike | A short experiment to answer a technical question. Its code is thrown away |
| Sprint | A fixed period in which the team finishes a chosen set of stories |
| Story points | The relative size of a story. They are not hours |
| Subtask | A part of a story. Each story has one called "Update docs" |
| Three Amigos | The analyst, the developer and the tester read a ticket together before any code |
| Vertical slice | A thin story that goes from the screen to the database, so a user can try it |

## Tests and coverage

| Term | Stands for | Meaning here |
|---|---|---|
| Allure | | The tool that shows the results of every test in one report |
| Branch coverage | | The share of the ways out of each `if` that the tests took |
| Code coverage | | The share of the code (lines, branches, methods) that the tests ran |
| Cucumber | | The tools that run Gherkin. Ours are Reqnroll (C#) and playwright-bdd (browser). See [ADR-007](design/adrs/ADR-007-gherkin-functional-tests.md) |
| Data table | | A table inside a Gherkin scenario, such as the appointments that exist at the start |
| E2E | End-to-end | A test through the real browser, as a user would do it. The few at the top of the pyramid |
| Functional coverage | | The share of the requirements that a passing test proves. It must be 100% for every finished story |
| Gate | | A check that blocks the merge when it fails |
| Gherkin | | The plain language of our functional tests: Feature, Rule, Scenario, Given, When, Then |
| Integration test | | Checks that several real parts work together, such as the API and SQL Server |
| Mock | | A fake part that replaces a real one in a unit test |
| Method coverage | | The share of the methods that at least one test runs |
| MSW | Mock Service Worker | A library that fakes the API in the web app's tests. Planned |
| Mutation testing | | Breaks the code on purpose, to check that a test notices. Planned |
| Regression | | Something that used to work and no longer does |
| Scenario | | One example in Gherkin, run as a test |
| Smoke test | | A quick check that the app starts and answers |
| Step | | The code behind one sentence of a scenario |
| Test pyramid | | Many fast unit tests, fewer integration tests, very few E2E tests. Our target is 70/20/10 |
| Unit test | | Checks one small piece of code alone, in milliseconds |

## Pipeline and security

| Term | Stands for | Meaning here |
|---|---|---|
| Artifact | | A file that a pipeline run saves, such as a report |
| Branch | | A separate line of work in Git. We use one per story |
| CD | Continuous Delivery, or Deployment | Every merged change can be released automatically. Planned here, not built yet |
| CI | Continuous Integration | Every change is built and tested automatically |
| CodeQL | | GitHub's scanner that looks for security mistakes in our code |
| CVE | Common Vulnerabilities and Exposures | The public list of known security holes, used to check our packages |
| GitHub Actions | | The service that runs our pipelines |
| GitHub Pages | | The free website where our reports are published |
| Merge | | Adding a branch to `main`, after review |
| PR | Pull Request | A proposal to merge a branch. This is where the checks and the review happen |
| Secret | | A password or token stored by GitHub, never written in the code |

## Technical terms

| Term | Stands for | Meaning here |
|---|---|---|
| API | Application Programming Interface | How the web app talks to the C# server |
| ARIA | Accessible Rich Internet Applications | Labels that let screen readers understand a page |
| CLI | Command-Line Interface | A program used by typing commands, such as `gh` |
| CRUD | Create, Read, Update, Delete | The four basic operations on data |
| DACPAC | Data-tier Application Package | One file that holds the whole database schema |
| DST | Daylight Saving Time | The clock change in spring and autumn. A classic source of bugs in a scheduler |
| EF Core | Entity Framework Core | The library that connects C# objects to SQL tables |
| HTTP | Hypertext Transfer Protocol | How browsers and servers talk. 201 is created, 400 invalid, 404 not found, 409 conflict |
| JSON | JavaScript Object Notation | The text format that the API sends and receives |
| JWT | JSON Web Token | A signed pass that proves who is signed in. Planned |
| SDK | Software Development Kit | The tools needed to build, such as the .NET SDK |
| SQL | Structured Query Language | The language of the database |
| UI | User Interface | The screens |
| UTC | Coordinated Universal Time | The world's reference time. We store every date in it |
| YAML | YAML Ain't Markup Language | The readable text format of our pipelines and of the catalogue |
