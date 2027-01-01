---
id: "ADR-002"
title: "Merge gate: automated checks, AI review, then human approval"
status: "accepted"
date: "2027-01-01"
focus_track: "security"
supersedes: ""
superseded_by: ""
---

# ADR-002: Merge gate: automated checks, AI review, then human approval

## Status
Accepted on 2027-01-01, when pull request 3 was merged.

## Context
Changes reach `main` only through pull requests. We want an agent to review each one, known
vulnerabilities to block a merge, and a person to make the final decision.

GitHub does not let authors approve their own pull request. This repository has one
maintainer, so requiring an approving review would block every merge.

## Decision
We will require two checks on `main`, both from `.github/workflows/ci.yml`.

```mermaid
flowchart LR
    PR[Pull request] --> B[Build and lint]
    B --> U[Unit and<br/>coverage gate] --> I[Integration] --> E[End-to-end] --> R[Test report]
    B --> A[AI review]
    PR --> C[CVE scan]
    PR --> Q[CodeQL]
    R --> G{Quality gate}
    A --> G
    C --> G
    Q --> G
    G -- pass --> H{Human approval}
    H -- approved --> M[Squash merge, branch deleted]
```

- **Quality gate** passes only if every job before it succeeded. A skipped job counts as a failure.
- **CVE scan** fails on a High or Critical vulnerability in any NuGet or npm dependency. It also
  runs weekly, because vulnerabilities are published after code is merged.
- **CodeQL** looks for vulnerabilities in our own code. Branch rules block High or Critical alerts.
- **AI review** comments on the pull request and blocks the merge if it requests changes.
- **Jira bugs:** if a test fails or the AI review requests changes, the pipeline creates a bug under the
  story, or adds a comment if that bug is still open (added with SCRUM-102).
- **Human approval** uses the protected `human-review` environment, which a sole maintainer can
  approve. When a second maintainer joins, require an approving review instead, and check then that a
  workflow cannot give it: workflows may open and approve pull requests since ADR-004.
- Third-party actions are pinned to a commit, so a moved tag cannot change what runs.
- `scripts/configure-github.sh` applies the repository settings.

## Consequences
- The reviewer is asked only after the automated checks pass.
- A new vulnerability in an existing dependency can block an unrelated pull request.
- The agent can be wrong. Re-run its job or fix the finding; there is no bypass.
- Pull requests from forks cannot pass, because GitHub withholds secrets from them.
- The agent needs a Claude credential and uses its quota on every push.
- The unit job also fails when unit tests cover less than 80% of the lines (added with SCRUM-30,
  see [unit test standards](../../unit-test-standards.md)). The domain has no code to measure yet.
