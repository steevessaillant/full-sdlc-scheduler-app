# Methodology: from a need to a proven feature

How a need becomes a Jira ticket, then code that is proven to do what the ticket says.

The method is **Specification by Example**, also called BDD or ATDD: we write concrete examples
**before** any code, and the examples become the tests. The rest of the process (branches, review,
statuses) is in [sdlc-description.md](sdlc-description.md).

## 1. Three decisions

| Decision | Means | Why |
|---|---|---|
| **One epic = one feature** | "Prevent double bookings", not "API and data" | The coverage of an epic tells whether a feature works |
| **One story = one vertical slice** | A thin piece that goes from the screen to the database | The user can try it as soon as it is merged |
| **Functional coverage = 100%** | Every rule of a finished story is proven by a test | Less than 100% means that a promise is not checked |

Plumbing epics (pipeline, tests, setup) have no feature and no slice. They are not part of functional
coverage.

## 2. The four levels

| Level | Is | Example |
|---|---|---|
| Epic | A feature | Book and manage appointments (SCRUM-6) |
| Story | A vertical slice | Book a time slot with a simple form (SCRUM-15) |
| Requirement | One rule, with a permanent ID | `SCRUM-15-AC2`: an appointment without a title is refused |
| Test | The proof | The test that sends an appointment without a title, and is refused |

### What a vertical slice is

```mermaid
flowchart TB
    subgraph before["Before: one story per layer"]
        direction TB
        S1["Story: all the screens"]
        S2["Story: all the API"]
        S3["Story: all the tables"]
    end
    subgraph now["Now: one story per slice"]
        direction LR
        A["See the list<br/>screen + API + tables"] --> B["Book<br/>form + API + tables"] --> C["Edit, cancel<br/>panel + API + tables"]
    end
    before --> now
```

- **Thin:** one thing the user can do. The next slice adds the next thing.
- **Complete:** it has its screen, its API, its tables and its tests at every layer it needs.
- **Visible:** after the merge, somebody can open the page and use it.

A **spike** is something else: a short experiment to answer a technical question. Its code is thrown away.

## 3. The steps

```mermaid
flowchart LR
    subgraph A["A. The analyst writes"]
        direction TB
        a1["1 Need"] --> a2["2 Limits"] --> a3["3 Rules"] --> a4["4 Examples"] --> a5["5 Questions"]
    end
    subgraph B["B. The team agrees"]
        direction TB
        b6["6 Three Amigos"] --> b7["7 Split, estimate"] --> b8{"8 Ready?<br/>The owner approves"}
    end
    subgraph C["C. The pipeline proves"]
        direction TB
        c9["9 Permanent IDs"] --> c10["10 Tests fail"] --> c11["11 Code"] --> c12["12 Pull request"] --> c13["13 Merge, verify"]
    end
    A --> B --> C
```

**A. The analyst writes the ticket**

1. **Need.** Who wants it, what they want, and why: "As a..., I want..., so that...".
2. **Limits.** What is in this ticket, and what is not.
3. **Rules.** One behaviour per rule.
4. **Examples.** Real values for each rule: a normal case, an error, and a limit case when there is one.
5. **Questions.** What nobody decided yet. A guess is never written as a rule.

**B. The team agrees**

6. **Three Amigos.** The analyst, the developer and the tester read the ticket together and look for what
   is missing.
7. **Split and estimate.** Too many rules for one thin slice? Make two stories. Then give the points.
8. **Definition of Ready** (section 5). The owner approves. Without that, nobody codes.

**C. The pipeline proves it**

9. Each rule gets a permanent ID in the [catalogue](docs/requirements/catalogue.yml).
10. The tests are written from the examples, and they **fail first**.
11. The code is written until they pass.
12. The pull request shows each rule with the test that proves it.
13. Merge, publish, verify. Then the ticket closes.

## 4. The ticket

Copy this into the description of a new story:

```markdown
**Acceptance criteria**

* One rule per line

**Examples**, in Gherkin (the rules for writing it are in gherkin-cucumber.md, section 3)

@api @epic:E2_Book_and_manage_appointments @SCRUM-15
Feature: What the user can do

  Rule: The rule in a few words

    @SCRUM-15-AC3
    Scenario: The case in a few words
      Given the situation before
      When the user does something
      Then this must happen

**Not in this story:** what comes later, with its ticket

**Questions for the owner**

1. The question. Suggested answer: ...

**Depends on** the tickets that must be finished first
```

**When a ticket has an open question, give it the Jira label `question`.** The ticket is then on the page of
[open questions](https://steevessaillant.github.io/full-sdlc-scheduler-app/questions/), which is updated after each pipeline run on `main` and after each **Build a story**.

1. The owner answers in a comment on the ticket.
2. Claude Code writes the answer into the rules, removes the question, then removes the label.
3. The ticket leaves the page at the next run.

The pipeline does the same: it adds the label when it asks its questions, and removes it when the story is clear.

**Example**, for one rule of SCRUM-15, "the end is after the start":

| Case | Given | When | Then |
|---|---|---|---|
| Normal | Room A exists | I book room A from 10:00 to 11:00 | It is created (201), and it is in the list |
| Error | Room A exists | I book room A from 11:00 to 10:00 | It is refused (400), and the form says why |
| Limit | Room A exists | I book room A from 10:00 to 10:00 | It is refused (400), and the form says why |

The limit case matters most: a test with only the first two lines would still pass if the code wrongly
accepted an appointment of zero minutes.

## 5. Definition of Ready

A story can start only when:

- [ ] its need says who, what and why
- [ ] it is one thin slice, from the screen to the database
- [ ] each rule is one behaviour, and a test can check it
- [ ] each rule has its examples
- [ ] no question is open
- [ ] the stories it depends on are finished
- [ ] it has an epic, points, an assignee and its "Update docs" subtask
- [ ] the owner approved it

## 6. The tests of a slice

| Layer | Proves | Every story that has... |
|---|---|---|
| Unit | The business rules, with every example | ...a rule |
| Integration | The API with a real database: the normal case, validation errors, 404 and 409 | ...an endpoint |
| Component | The form, the list or the calendar, with its errors and its empty state | ...a screen |
| End-to-end | One complete journey in the browser | ...a critical journey. The whole app keeps 5 to 8 of them |

The functional tests, through the API and in the browser, are written in **Gherkin**
([ADR-007](docs/design/adrs/ADR-007-gherkin-functional-tests.md)). All the others stay in plain code.

Most examples are checked by unit tests, which are fast. An end-to-end test does not repeat them all.

## 7. Functional coverage: 100%

> Functional coverage = proven rules ÷ approved rules, for the finished stories. **It must be 100%.**

- **Proven** means that every test layer the rule needs has a test, and that all its tests pass. A rule
  that is only partly tested counts as not proven.
- A story with one rule that is not proven **cannot be merged**.
- A rule proven on `main` must stay proven.
- Stories that are not built yet are shown apart. They never lower the result, and never hide a gap.
- A few rules cannot be checked by a test, such as the content of a document. They are listed by name, and
  the owner checks them. They are never counted as proven by a test.

Do not confuse it with the **80% gate**, which is about **code** coverage: the share of lines that the
unit tests run ([unit test standards](docs/unit-test-standards.md)).

## 8. Who does what here

| Role | Who |
|---|---|
| Product owner: answers the questions, approves the ticket and the merge | Steeves |
| Analyst: need, limits, rules, examples, questions | Claude Code, in a session with the owner |
| Developer and tester: tests, then code | AI in the pipeline ([ADR-004](docs/design/adrs/ADR-004-one-command-pipeline.md)) |
| Reviewer | AI first, then the owner |

## 9. The features and their slices

| Epic | Slices, in order |
|---|---|
| E2 Book and manage appointments | SCRUM-14 see the list → 15 book → 16 choose the dates → 17 edit or cancel → 1 search → 4 export |
| E10 Prevent double bookings | SCRUM-18 |
| E11 Manage resources | SCRUM-19 add and list → 23 rename and delete |
| E3 Calendar views | SCRUM-20 month, week, day → 21 book from a slot → 22 edit from the calendar → 2 time zones → 24 loading, errors, accessibility |
| E4 Recurring appointments | SCRUM-25 → 26 one occurrence or the series |
| E12 Reminders | SCRUM-27 |
| E5 Sign-in and permissions | SCRUM-28 sign in → 29 private data and roles |

SCRUM-24 is the one exception: it checks a quality of every screen instead of adding a slice.

## 10. What exists today

| Part of the method | State on 2027-01-02 |
|---|---|
| Epics = features, stories = slices | Done in Jira (SCRUM-140) |
| Catalogue with permanent IDs, and its check | Works (SCRUM-50) |
| AI refuses an unclear story and asks its questions in Jira | Works (SCRUM-102) |
| The pull request shows the test of each criterion | Works (SCRUM-102) |
| Functional tests in Gherkin, and the Cucumber report | Works (SCRUM-147), on trial until SCRUM-15 is specified |
| Examples in the tickets | Not yet: SCRUM-37, with SCRUM-15 first |
| The merge is blocked under 100% functional coverage | Not yet: SCRUM-39 |
| Published functional coverage report | Not yet: SCRUM-51 |
| The pipeline refuses a story without examples | Not yet: SCRUM-100 |

## 11. Sources

- [Specification by example](https://en.wikipedia.org/wiki/Specification_by_example) (Wikipedia)
- [Discovering BDD](https://cucumber-school.github.io/scripts/bdd-overview/index.html) (Cucumber School): discovery, formulation, automation
- [Introducing Example Mapping](https://cucumber.io/blog/example-mapping-introduction) (Cucumber): rules, examples and questions
- [Slicing your development work as a multi-layer cake](https://www.thoughtworks.com/en-au/insights/blog/slicing-your-development-work-multi-layer-cake) (Thoughtworks)
- [Slicing and splitting user stories](https://www.scrum.org/resources/blog/slicing-splitting-user-stories) (Scrum.org)
