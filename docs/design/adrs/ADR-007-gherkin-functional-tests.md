---
id: "ADR-007"
title: "Functional tests in Gherkin"
status: "proposed"
date: "2027-01-02"
focus_track: "testing"
supersedes: ""
superseded_by: ""
---

# ADR-007: Functional tests in Gherkin

## Status
Proposed on 2027-01-02, on trial. The owner decides after SCRUM-15 is specified: keep it, or go back to plain
tests. The steps are in [gherkin-cucumber.md](../../../gherkin-cucumber.md).

## Context
The owner approves examples in a Jira ticket, then AI writes tests from them. The owner must compare two
texts to know whether a rule is really tested. We want one text, from the ticket to the report.

## Options
| Option | For | Against |
|---|---|---|
| **Gherkin for functional tests only** | The approved example is the test; readable report | Code behind each sentence; three more packages |
| Gherkin for every test | One format | Unit tests become slow to write and to read |
| Plain tests only | Nothing new | The owner compares the example and the test by hand |

## Decision
We will write the functional tests through the API and in the browser in Gherkin.

- **API:** Reqnroll, the successor of SpecFlow, on xUnit. **Browser:** playwright-bdd, on Playwright.
- Unit, component and technical integration tests stay in xUnit and Vitest. The pyramid does not change: a few
  scenarios per rule, every other case in unit tests.
- Every scenario is inside a `Rule`. Its tags give the tool (`@api` or `@browser`), the epic, the Jira key, and the ID
  of the rule.
- Both tools write Cucumber messages to `TestResults/cucumber`. `scripts/cucumber.sh` makes one page from them, with
  Cucumber's own formatter. Runs on `main` publish it at `/cucumber/`.
- The scenarios are in the Allure report too. A few lines per tool add what Allure does not take from Gherkin: the
  `Rule`, the epic and the Jira link.
- In C#, steps read a data table with our `ToRows<T>()`. Reqnroll's `CreateSet` silently ignores a misspelled column and
  reads a `TimeOnly` as 00:00. An architecture test forbids it in the steps.

## Consequences
- The owner reads the same text in the ticket and in the report.
- A wrong result, or a sentence without code, makes the run fail.
- A step that checks nothing is always green. The Gherkin does not show it: each scenario is seen failing first, and
  the review reads the steps.
- AI cannot skip a scenario or change how tables are read: `scripts/protect-checks.sh` refuses it.
- Nothing checks yet that a scenario is the text approved in Jira. That is step 3 of the plan.
- The browser scenarios do not show their data tables in Allure, only on the Cucumber page.
