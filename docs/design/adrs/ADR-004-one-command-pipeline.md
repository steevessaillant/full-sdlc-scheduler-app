---
id: "ADR-004"
title: "One-command pipeline: AI builds one Jira story and opens the pull request"
status: "proposed"
date: "2027-01-01"
focus_track: "security"
supersedes: ""
superseded_by: ""
---

# ADR-004: One-command pipeline: AI builds one Jira story and opens the pull request

## Status
Proposed. Accepted when the owner merges the pull request of SCRUM-102.

## Context
We want to go from a Jira story to a pull request with one command, and to see for each story which
test proves each acceptance criterion. The project is for learning, so the pipeline must stay simple.

The text of a story ends up in front of an AI that can run commands. That AI must not hold
credentials that could change Jira or GitHub.

## Decision
`scripts/run-full-cicd.sh` starts `.github/workflows/ai-developer.yml` with the GitHub CLI. The owner
starts it by hand, one story at a time. Each job gets only the credentials it needs.

```mermaid
flowchart TD
    S["run-full-cicd.sh SCRUM-n"] --> C{"Check the story<br/>AI, read only"}
    C -- "not clear" --> Q["Questions in Jira, stop"]
    C -- "clear" --> B["Build and test<br/>AI writes tests, then code"]
    B --> T{"Build, all tests,<br/>80% coverage gate"}
    T -- "fail" --> X["Bug under the story,<br/>story back to À faire"]
    T -- "pass" --> F["Functional coverage:<br/>one test per criterion"]
    F --> P["Open the pull request"]
    P --> G["Merge gate (ADR-002)"]
```

| Job | AI | Jira token | GitHub token |
|---|---|---|---|
| Check the story | reads files only | only in the steps before and after the AI | read |
| Build and test | edits files, runs the project's tools | none | read |
| Open the pull request | none | yes | write |

- The workflow runs the build, the tests and the gate again itself, after the AI has finished.
- The AI names the test for each criterion. A script, `story-coverage.sh`, looks that test up in the
  results and marks the criterion as proven only if the test carries the story's key, ran and passed.
- `protect-checks.sh` refuses a change that weakens the checks: to the workflows, the build, test and
  coverage scripts, their settings, the npm commands or the architecture tests, or code left out of the
  coverage.
- After the merge, the last job of `ci.yml` moves the issue and its subtasks to Terminé, only if the whole
  pipeline on `main` passed, publication included (SCRUM-138). If a subtask is not even in
  review, such as a bug nobody fixed, the issue stays open and a comment names it.
- `tests/scripts` tests these scripts against an imitation of Jira, in CI.

## Consequences
- Nothing can merge without the owner. The pull request goes through the merge gate like any other.
- GitHub does not start checks by itself on a pull request opened by a workflow. The owner clicks
  **Approve workflows to run**. Avoiding this click would need another token with write access.
- A passing test is not always the right test. The reviewer still checks that it proves its criterion.
- A criterion that no test can prove, such as a document, shows ⚠️: the reviewer checks it.
- The AI could still write a weak test, or change an existing test or a project file, because stories need
  that. The AI review and the owner look for it.
- GitHub has one setting for letting workflows open and approve pull requests. It gives no way around the
  merge gate, which relies on the checks and on the protected environment, not on approvals.
- Stories that change a protected file, such as a new project with its layer rule, or that need a sign-off are still built by hand.
- Each run uses the quota of the Claude credential.
