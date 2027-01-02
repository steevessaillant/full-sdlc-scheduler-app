# Plan: Gherkin and Cucumber

**State: approved by the owner on 2027-01-02.** Step 1 is built (SCRUM-147). The decision is recorded in
[ADR-007](docs/design/adrs/ADR-007-gherkin-functional-tests.md).

In this document, **the owner** is Steeves, who approves each ticket and each merge.

## 1. The idea

The examples that the owner approves in a Jira ticket **become the tests**. The owner reads one text, in plain English,
from the ticket to the report. Today the examples are a table, and AI writes separate tests that the
owner must compare with it.

- **Gherkin** is the language: `Feature`, `Rule`, `Scenario`, `Given`, `When`, `Then`.
- **Cucumber** is the family of tools that runs it. Ours are **Reqnroll** (C#) and **playwright-bdd** (browser).

## 2. What is in Gherkin, and what is not

| Tests | Format | Why |
|---|---|---|
| Unit (C# and React components) | Plain xUnit and Vitest, as now | Fast and technical. Read by developers |
| **Functional tests through the API** | **Gherkin**, with Reqnroll | They prove the rules that the owner approved |
| **Browser tests (end-to-end)** | **Gherkin**, with playwright-bdd | They show a complete journey of a user |
| Technical integration tests, such as the database | Plain xUnit, as now | They prove no business rule |

**The pyramid does not change.** Each rule has a few scenarios: the normal case, the error and the limit. All
the other cases stay in unit tests. The whole app keeps 5 to 8 browser scenarios.

## 3. In the Jira ticket

Yes, the Gherkin is written in the ticket. It replaces the table of examples. For one rule of SCRUM-15:

```gherkin
@api @epic:E2_Book_and_manage_appointments @SCRUM-15
Feature: Book a time slot

  Rule: The end is after the start

    @SCRUM-15-AC3
    Scenario: Normal booking
      Given Room A exists
      When I book Room A from 10:00 to 11:00
      Then the booking is created

    @SCRUM-15-AC3
    Scenario Outline: Refused booking
      Given Room A exists
      When I book Room A from <start> to <end>
      Then the booking is refused because "The end must be after the start"

      Examples:
        | case             | start | end   |
        | end before start | 11:00 | 10:00 |
        | same time        | 10:00 | 10:00 |
```

(The error message is an example. The owner decides the real one when we specify SCRUM-15.)

**Data tables** are supported in both tools, for C# and for TypeScript:

```gherkin
    Scenario: The list shows every appointment
      Given these appointments exist:
        | Title   | Room   | Start | End   |
        | Review  | Room A | 10:00 | 11:00 |
        | Support | Room B | 13:00 | 13:30 |
      Then the list shows 2 appointments
```

Rules for writing it:

- Write what the user does and sees, never a click or an HTTP code. The code behind the sentence checks the 400.
- `@api` or `@browser` says which tool runs it. A ticket that needs both has two blocks.
- `@SCRUM-15-AC3` is the permanent ID of the rule, from the [catalogue](docs/requirements/catalogue.yml).
  It goes on each **scenario**: Allure ignores a tag on a `Rule`.
- A question is never written as a scenario. It stays under **Questions for the owner**, with the label `question`.

## 4. From the ticket to the report

```mermaid
flowchart LR
    A[The owner approves the<br>Gherkin in Jira] --> B[A script copies it<br>to a .feature file]
    B --> C[AI writes the code<br>behind each sentence]
    C --> D[The pipeline<br>runs it]
    D --> E[The owner reads the<br>same text in the report]
```

| Question | Answer |
|---|---|
| Where is the official text? | In **Jira** until the merge, then in the **repository**. To change a rule later, we write a new ticket |
| Can AI change a scenario so that it passes? | No. The pipeline compares the file with the ticket, and stops if one word is different |
| What if a sentence has no code behind it? | The run fails |
| What if a scenario fails? | The merge is blocked, as for any test |

## 5. The reports

![Cucumber report of the trial](docs/images/cucumber-report.png)

This picture is from the trial, with a false booking. The app has no booking yet.

| Report | What you see | Change |
|---|---|---|
| **Cucumber (new)**, published at `/cucumber/` | The Gherkin text with ✅ or ❌ on each line, for the API and the browser on one page | New |
| Tests (Allure) | The same scenarios beside all the other tests: layer, epic, feature, **rule**, steps and Jira link | Scenarios added |
| Functional coverage (SCRUM-51) | Which approved rules have **no** scenario. The Cucumber page cannot show what is missing | Later, as planned |

**Every new report gets its row in the README table**, in the pull request that publishes it.

## 6. What the trial proved

Done on 2027-01-02 in a temporary copy of the repository:

| Check | Result |
|---|---|
| Reqnroll 3.3.4 runs with our .NET 10 and xUnit 2, beside the existing tests | Works |
| playwright-bdd 10.0.0 runs with our Playwright 1.63, beside the existing test | Works |
| A wrong result, and a sentence without code, make the run fail | Works, for both tools |
| Allure shows the steps, the values of each example, the epic and the Jira link | Works, with stable version 2.15.0 |
| Data tables in C# (Reqnroll) | Works with our own `ToRows<T>()`. By default, Reqnroll reads a `TimeOnly` as 00:00 and ignores a misspelled column **without any error**. With `ToRows`, any mistake in a table is an error |
| Data tables in TypeScript (playwright-bdd) | Works |
| Data tables in the reports | Cucumber page: shown as a table. Allure: attached as a CSV file for the API, **not shown** for the browser |
| Allure shows the `Rule` | Not by itself. A few lines of our own code add it: works |
| One Cucumber page for the API and the browser | Works |
| The pull request table of proven criteria accepts a scenario as proof | Works for the API |
| On the owner's Windows PC, and colours for Gherkin in VS Code | **Not checked yet** |
| The Gherkin block comes out of Jira without any change | **Not checked yet** (step 3) |

## 7. The steps

One step, one pull request, then we stop and the owner looks at it.

| Step | Ticket | What you get |
|---|---|---|
| 1 (built) | SCRUM-147 | Both tools installed, two small real scenarios (health check by API, home page in the browser), the Cucumber page online, README, ADR-007, method and glossary updated |
| 2 | SCRUM-37 | SCRUM-15 specified with the owner, in Gherkin. The owner judges if it is easy to read |
| 3 | New ticket | The script that copies the Gherkin from Jira, and the check that AI did not change it |
| 4 | SCRUM-39 | The 100% gate: a rule without a passing scenario blocks the merge |
| 5 | SCRUM-51 | The functional coverage report |

Then SCRUM-14, 15 and 16 go through the pipeline, as planned.

**After step 2 the owner decides:** keep Gherkin, or go back to plain tests. ADR-007 records it.

## 8. The risks

| Risk | What we do |
|---|---|
| The code behind a sentence checks nothing, and the scenario is always green | Each new scenario is seen failing first. The AI review checks the steps. Reading the Gherkin does not show it |
| Too many slow scenarios | A few per rule, the rest in unit tests. The tests share one SQL Server (SCRUM-31) |
| A data table is read wrongly, and the test still passes | `ToRows<T>()` refuses any mistake, and has its tests. Another test forbids Reqnroll's own way |
| Sentences become technical | The writing rules of section 3, checked when the owner approves the ticket |
| More to maintain: three packages and the steps | Only for functional tests. We stop after step 2 if it does not help |

## 9. Later, not in this plan

**Xray.** It will be used when this method is well established. Nothing is built for it now. Each scenario already has a
permanent ID, which should help to connect it later. Its documentation is not read yet.

## 10. Decisions of the owner

Both approved on 2027-01-02:

1. The steps of section 7.
2. Jira is the official text until the merge, then the repository. Two official texts would end up different.
