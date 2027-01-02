# How AI fixes bugs

A bug never starts its own fix. It is created in Jira, someone puts it in the sprint, and **you** start
the pipeline. A bug that stays in the backlog waits there, open. Only a
[critical bug](#4-critical-bugs-claude-code-fixes-them-at-once) skips the queue.

```mermaid
flowchart TD
    F["Something is broken"] --> B["Bug in Jira, label: bug"]
    B --> Q{"Where is the bug?"}
    Q -- "in a story not merged yet" --> S["Subtask of the story:<br/>already in the same sprint"]
    Q -- "in merged code" --> K["Task in the backlog,<br/>linked to its story"]
    K -- "critical" --> C["Claude Code fixes it now,<br/>in the session with you"]
    C --> PR
    K --> P["You move it to the active sprint"]
    P --> R["You run<br/>run-full-cicd.sh SCRUM-n"]
    R --> A["AI writes a test that fails,<br/>then the fix"]
    A --> PR["Pull request and checks"]
    S --> H["Fixed on the branch<br/>of the story's pull request"]
    H --> PR
    PR --> M["You approve and merge"]
    M --> D["Terminé"]
```

## 1. Who creates the bug

| What happens | Who creates the bug |
|---|---|
| A test fails on a pull request | The pipeline |
| The AI review asks for changes on a pull request | The pipeline |
| A test still fails when AI has finished building a story | The pipeline |
| A person, or AI working on something else, finds a problem | That person, or Claude Code. AI in the pipeline cannot write to Jira: it describes the bug in its pull request |

If the same problem comes back while its bug is open, the pipeline adds a comment instead of a second bug.

## 2. How it gets into the sprint

**A bug in a story that is not merged yet** is a subtask of that story, so it is always in the story's
sprint. The story cannot close while the bug is open.

**A bug in merged code** is a task of its own, linked to the story it comes from. To plan it:

1. Open the **Backlog** in Jira. To see only the bugs, filter on the label `bug`.
2. Move the bug into the active sprint: now if it is urgent, otherwise at the next sprint planning.
3. Its place in the sprint is its priority. At the top, it is taken first.

Check that it says what is wrong, how to reproduce it and what is expected, as acceptance criteria.
If something is missing, the pipeline asks for it in a Jira comment.

## 3. What starts the fix

You do, with the same command as for a story:

```bash
./scripts/run-full-cicd.sh SCRUM-118
```

| Command | What it takes |
|---|---|
| With a key | That bug, even if it is still in the backlog |
| Without a key | The first issue **À faire** in the active sprint, bug or story. Never the backlog, and never a subtask |

AI then writes a test that fails because of the bug, fixes the code, and opens a pull request that adds
the bug to [bugs.md](bugs.md). You approve and merge it. When the pipeline on `main` has
passed, it moves the bug to **Terminé**.
The steps and the possible results are in [install.md](install.md#build-a-story-with-one-command).

## 4. Critical bugs: Claude Code fixes them at once

A bug is critical if it cannot wait for the sprint: `main` does not build or its tests fail, a secret or a
security hole is exposed, data can be lost, or nobody can merge.

It does not go through the pipeline or to another AI agent. **Claude Code fixes it itself, in the session
with you**, before any other work. The rest does not change: the bug is created in Jira first, in the active
sprint, with the priority **Highest**. The fix has a test and its own pull request, and you approve the merge.

## 5. What the pipeline cannot fix yet

- **A bug in a pull request that is still open.** The pipeline always starts from `main`, where that code
  does not exist yet. Ask Claude Code to fix it on the branch of the pull request, or fix it yourself.
  The checks start again after the push. Then move the bug to **En cours de revue**: if you forget, the
  story stays open after the merge and a Jira comment names the bug.
- **A bug in the workflows, or in the scripts and settings that decide whether the checks pass.** AI is not
  allowed to change them in the pipeline ([ADR-004](docs/design/adrs/ADR-004-one-command-pipeline.md)).
  These are fixed outside the pipeline, with a pull request as usual.
