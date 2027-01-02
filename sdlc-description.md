# How work is delivered here (process description)

This is the working agreement for the repository. Like everything else here, it is part of
the teaching material: the app is a vehicle, the process, the tests and the pipeline are the
subject (see `notes.md`). How a ticket is written before any code is in
[methodology.md](methodology.md). The SDLC phases and artifacts are explained in
`agentic-sdlc_sdlc_explained.md`.

## 1. Rules

1. **Everything is tracked in Jira.** Every user story and every task is a Jira issue in
   project SCRUM (steevessaillant.atlassian.net). No work starts without an issue, and no
   issue is closed without its review. This includes documentation, process, pipeline and
   SDLC-phase work, not only application features.
2. **Everything goes through the review process** (section 4), by **pull request**.
3. **Nothing is pushed directly to `main`.** `main` only changes by merging a reviewed pull
   request.
4. **The author is never the reviewer** for the same change.
5. **Everything created has a script that recreates it**, kept in `/scripts`.
6. **Pipelines are GitHub Actions.**
7. **One pull request per story**, with its tests and its documents.
8. **Every story has an "Update docs" subtask**, for the README and the other documents it affects.
9. **A ticket is not resolved while one of its subtasks is open.**
10. **Every issue has an assignee**: the owner, even when an AI agent does the work.

### The one exemption

**SCRUM-35 "App bootstrapping"** is the only item delivered without review. It covers the
initial repository, scaffold, `scripts/scaffold.sh`, `README.md`, `notes.md`, `CLAUDE.md`,
`plan.md` and the SDLC explainer, all pushed straight to `main` before this process was
adopted. It is marked **Terminé** (done). Every item after SCRUM-35 follows this document.

## 2. Jira workflow

Statuses on the SCRUM board:

| Status (Jira name) | Meaning |
|---|---|
| À faire | To do: not started. It can start when it meets the [definition of ready](methodology.md#5-definition-of-ready) |
| En cours | In progress: a branch exists and work is under way |
| En cours de revue | In review: the pull request is open, waiting for the reviewer |
| Terminé | Done: the pull request is merged and the definition of done is met |

```mermaid
stateDiagram-v2
    direction LR
    [*] --> todo: issue created and refined
    todo: À faire
    doing: En cours
    review: En cours de revue
    done: Terminé
    todo --> doing: branch created
    doing --> review: pull request opened
    review --> doing: changes requested
    review --> done: approved and merged
    done --> [*]
```

Rules:
- An issue moves to **En cours** when its branch is created, to **En cours de revue** when
  its pull request is opened, and to **Terminé** only when the pipeline on `main` has passed after the merge.
- **A story or task is never moved to Terminé by its author** without a merged PR
  (the only exception is SCRUM-35).
- An issue moves to **Terminé** only after all its subtasks, "Update docs" included.
- **A bug is created in Jira before it is fixed**, with the label `bug`, the problem, how to reproduce
  it and what is expected. It is linked to its story and listed in [bugs.md](bugs.md), until Xray is
  added to Jira. A bug in the story being built is a subtask of that story and is fixed in its pull
  request. A bug in merged code is a task linked to the story, with its own pull request.
  The pipeline creates the bug itself when a test fails on a pull request, or when the AI review asks
  for changes. [How AI fixes bugs](how_to_ai_fix_bugs.md) explains what happens next.
- Every issue has a parent epic, story points (stories), acceptance criteria and an assignee. Work
  discovered along the way becomes a new Jira issue, not a hidden extra in a pull request.

## 3. Branches, commits and pull requests

- **Branch**: `feature/SCRUM-<n>-<short-slug>` (for example
  `feature/SCRUM-15-create-appointment`). Use `fix/SCRUM-<n>-...` for bug fixes and
  `docs/SCRUM-<n>-...` for documentation-only changes. One issue, one branch, one pull
  request.
- **Commits**: start the message with the Jira key (`SCRUM-15: reject end before start`).
  Small, focused commits.
- **Pull request**:
  - Title: `SCRUM-<n>: <summary>`.
  - Description: what and why; the Jira issue link; the acceptance criteria and how each is
    met; the tests added per pyramid layer; how to run them (the script); screenshots for UI
    changes.
  - Target branch: `main`.
- **Merge**: squash merge once the review is approved and CI is green; delete the branch.
  The pipeline on `main` then moves the Jira issue to **Terminé**, if everything passes.

The owner can have AI do all of this, up to the pull request, for one story with
`./scripts/run-full-cicd.sh SCRUM-<n>` ([ADR-004](docs/design/adrs/ADR-004-one-command-pipeline.md)).
The review and the merge stay the same.

The life of one change, from Jira issue to merge:

```mermaid
flowchart TD
    A["Jira issue SCRUM-n exists<br/>status: À faire"] --> B["Create branch<br/>feature/SCRUM-n-slug<br/>status: En cours"]
    B --> C["Write tests first, then code<br/>run the scripts locally"]
    C --> D["Push branch and open pull request to main<br/>status: En cours de revue"]
    D --> E{"Quality gate green?<br/>tests, scans, AI review"}
    E -- "No" --> C
    E -- "Yes" --> F{"Reviewer approves?<br/>reviewer is not the author"}
    F -- "Changes requested" --> C
    F -- "Approved" --> G["Squash merge to main<br/>delete the branch"]
    G --> P{"Pipeline on main green?<br/>reports published"}
    P -- "Yes" --> H["Jira issue moves to Terminé"]
    P -- "No" --> Y["Issue stays En cours de revue<br/>fix it"]
    F -. "same blocker 3 times" .-> X["Escalate to the repository owner"]
```

Who acts at each step:

```mermaid
sequenceDiagram
    autonumber
    actor Author
    participant Jira
    participant GitHub as GitHub pull request
    participant CI as GitHub Actions CI
    actor Reviewer
    Author->>Jira: Pick issue, move to En cours
    Author->>GitHub: Push feature/SCRUM-n branch, open PR
    Author->>Jira: Move to En cours de revue
    GitHub->>CI: Run the tests, the scans and the AI review
    CI-->>GitHub: Quality gate, then wait for approval
    Reviewer->>GitHub: Review against the checklist
    alt Changes requested
        Reviewer-->>Author: List each blocker
        Author->>GitHub: Push fixes
    else Approved
        Reviewer->>GitHub: Approve the human-review step
        Author->>GitHub: Squash merge
        GitHub->>CI: Run the pipeline on main
        CI->>Jira: Move to Terminé, if it passed
    end
```

## 4. The review process

A pull request is ready to merge only when **all** of these hold:

| # | Check | Who / what |
|---|---|---|
| 1 | CI is green: build, unit tests, integration tests, E2E (pyramid order, fail fast) | GitHub Actions ([ADR-002](docs/design/adrs/ADR-002-merge-gate.md)) |
| 2 | No High or Critical vulnerability (CVE scan, CodeQL), and the AI review approves | GitHub Actions |
| 3 | Coverage gate met: unit tests cover 80% of the lines ([standards](docs/unit-test-standards.md)) | GitHub Actions |
| 4 | Acceptance criteria of the Jira issue are each met and demonstrated | Reviewer |
| 5 | Tests exist at the right pyramid layers for the change, with the layer and requirement tags | Reviewer |
| 6 | Requirements and design stay in sync: FR, NFR, US, ADR and the traceability matrix are updated where the behaviour changed | Reviewer |
| 7 | No secrets, no unreviewed dependencies, input validated (security check) | Reviewer |
| 8 | Anything created has a script that recreates it | Reviewer |
| 9 | Documentation updated in the same pull request ("Update docs" subtask) | Reviewer |

Reviewer rules:
- After the merge, the author verifies the pipeline on `main` and the published or running result before
  calling the work done.
- The reviewer is **not the author**. For work written by Claude, the reviewer is the
  repository owner (or an independent review agent, plus the owner for anything affecting
  process, architecture or requirements).
- Review outcome is one of **Approved**, or **Changes requested** with each blocker listed.
  After changes, the reviewer re-reviews.
- If the same blocker comes back three times, stop and escalate to the owner instead of
  looping.
- The SDLC human checkpoints still apply on top of pull-request review: the **requirements
  sign-off** (end of Define) and the **design and ADR sign-off** (end of Design), and the
  operate go/no-go.

## 5. Definition of done

An issue is done when:
1. The pull request is **merged to `main`** after an **approved review**.
2. All acceptance criteria are met and **CI is green**. Functional coverage of the story is **100%**: each
   rule that a test can check is proven ([methodology.md](methodology.md#7-functional-coverage-100)).
3. Tests are in place at the appropriate layers and pass.
4. Requirements, design docs and traceability are up to date.
5. Scripts and documentation are updated.
6. All its subtasks are **Terminé**.
7. The Jira issue is **Terminé** and its key is in the merge commit.

## 6. Traceability

Jira is the system of record for **work**; the repository (`docs/`) is the system of record for
**requirements and design**. They are linked by key:

```mermaid
flowchart LR
    EP["Jira epic"] --> ST["Jira story or task<br/>SCRUM-n"]
    ST --> US["US file<br/>records the Jira key"]
    US --> REQ["FR and NFR"]
    REQ --> DES["Design<br/>ADR, CS, DI"]
    DES --> PLAN["PLAN"]
    PLAN --> BR["Branch<br/>feature/SCRUM-n-slug"]
    BR --> PR["Pull request<br/>SCRUM-n title"]
    PR --> TST["Tests<br/>unit, integration, E2E"]
    TST --> CI["CI"]
    CI --> CD["CD"]
    REQ -. "traceability matrix" .-> TST
```

Every US file names its Jira key, every branch and pull request name its Jira key, and the
traceability matrix maps requirements to stories and tests.

### Where the process sits in the SDLC phases

```mermaid
flowchart LR
    P1["1 Prepare"] --> P2["2 Define"]
    P2 --> S1{{"Human sign-off:<br/>requirements"}}
    S1 --> P3["3 Design"]
    P3 --> S2{{"Human sign-off:<br/>design and ADRs"}}
    S2 --> P4["4 Develop"]
    P4 --> P5["5 Verify"]
    P5 --> P6["6 Release"]
    P6 --> P7["7 Operate"]
    P7 --> S3{{"Human go or no-go:<br/>next cycle"}}
    S3 -. "next cycle" .-> P2
    P4 -. "each change" .-> PRF["Pull request and review<br/>section 3 and 4"]
    P5 -. "rework needed" .-> P4
```

Every phase's work is itself a Jira task delivered by pull request (for example SCRUM-37 for
Define and SCRUM-38 for Design).

## 7. Current status

See [plan.md](plan.md) for what is done and what comes next, and Jira for the official status.
