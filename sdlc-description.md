# How work is delivered here (process description)

This is the working agreement for the repository. Like everything else here, it is part of
the teaching material: the app is a vehicle, the process, the tests and the pipeline are the
subject (see `notes.md`). The SDLC phases and artifacts are explained in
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

### The one exemption

**SCRUM-35 "App bootstrapping"** is the only item delivered without review. It covers the
initial repository, scaffold, `scripts/scaffold.sh`, `README.md`, `notes.md`, `CLAUDE.md`,
`plan.md` and the SDLC explainer, all pushed straight to `main` before this process was
adopted. It is marked **Terminé** (done). Every item after SCRUM-35 follows this document.

## 2. Jira workflow

Statuses on the SCRUM board:

| Status (Jira name) | Meaning |
|---|---|
| À faire | To do: refined, has acceptance criteria, not started |
| En cours | In progress: a branch exists and work is under way |
| En cours de revue | In review: the pull request is open, waiting for the reviewer |
| Terminé | Done: the pull request is merged and the definition of done is met |

Rules:
- An issue moves to **En cours** when its branch is created, to **En cours de revue** when
  its pull request is opened, and to **Terminé** only after the merge.
- **A story or task is never moved to Terminé by its author** without a merged PR
  (the only exception is SCRUM-35).
- Every issue has a parent epic, story points (stories), and acceptance criteria. Work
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
  Then move the Jira issue to **Terminé**.

## 4. The review process

A pull request is ready to merge only when **all** of these hold:

| # | Check | Who / what |
|---|---|---|
| 1 | CI is green: build, unit tests, integration tests, E2E (pyramid order, fail fast) | GitHub Actions (once SCRUM-12 exists; until then the author runs the scripted tests and pastes the output) |
| 2 | Coverage gate met (80% line coverage of domain and services) | CI |
| 3 | Acceptance criteria of the Jira issue are each met and demonstrated | Reviewer |
| 4 | Tests exist at the right pyramid layers for the change, with the layer and requirement tags | Reviewer |
| 5 | Requirements and design stay in sync: FR, NFR, US, ADR and the traceability matrix are updated where the behaviour changed | Reviewer |
| 6 | No secrets, no unreviewed dependencies, input validated (security check) | Reviewer |
| 7 | Anything created has a script that recreates it | Reviewer |
| 8 | Documentation updated (README, CLAUDE.md, this file when the process changes) | Reviewer |

Reviewer rules:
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
2. All acceptance criteria are met and **CI is green**.
3. Tests are in place at the appropriate layers and pass.
4. Requirements, design docs and traceability are up to date.
5. Scripts and documentation are updated.
6. The Jira issue is **Terminé** and its key is in the merge commit.

## 6. Traceability

Jira is the system of record for **work**; the repository (`docs/`) is the system of record for
**requirements and design**. They are linked by key:

```
Jira epic -> Jira story/task (SCRUM-n) -> US (records the Jira key) -> FR / NFR
   -> design (ADR, CS, DI) -> PLAN -> branch feature/SCRUM-n-... -> pull request -> tests -> CI -> CD
```

Every US file names its Jira key, every branch and pull request name its Jira key, and the
traceability matrix maps requirements to stories and tests.

## 7. Current status

- Done: SCRUM-35 App bootstrapping (exempt from review).
- In review: SCRUM-36 (this document and the process changes), the first item to use this
  process.
- Next: SCRUM-37 (Define), SCRUM-38 (Design), then the Sprint 1 stories.
