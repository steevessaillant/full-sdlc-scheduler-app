# Bugs

Every bug, with its story, until Xray is added to Jira. Jira holds the details and the official status.

**Rule:** create the bug in Jira first, then fix it (see [sdlc-description.md](sdlc-description.md), section 2).
The pipeline creates it when a test fails on a pull request, or when the AI review asks for changes. The
pull request that fixes a bug adds it to this list. What happens next is in
[how_to_ai_fix_bugs.md](how_to_ai_fix_bugs.md).

| Bug | Story | Problem | Fix | Status |
|---|---|---|---|---|
| [SCRUM-114](https://steevessaillant.atlassian.net/browse/SCRUM-114) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | The job that opens the pull request could run a Jira script changed by AI, with the Jira token | The job goes back to `main` before it runs the script | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| [SCRUM-115](https://steevessaillant.atlassian.net/browse/SCRUM-115) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | A story without acceptance criteria passed as "0 of 0 criteria proven" | `story-coverage.sh` fails, so no pull request is opened | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| [SCRUM-116](https://steevessaillant.atlassian.net/browse/SCRUM-116) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | AI "proved" a document with a test that only looked for words in the README | AI is told not to write such a test. The criterion shows ⚠️ and the reviewer checks it | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| [SCRUM-117](https://steevessaillant.atlassian.net/browse/SCRUM-117) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | Starting a story again reopened its finished subtasks | `jira.sh` leaves an issue that is **Terminé** as it is | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| [SCRUM-118](https://steevessaillant.atlassian.net/browse/SCRUM-118) | [SCRUM-30](https://steevessaillant.atlassian.net/browse/SCRUM-30) | `prove-coverage-gate.sh` fails once the domain has a few tested lines, because it planted only one untested line. The gate itself worked | The script plants as many untested lines as there is code | Fixed in [13](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/13) |
| [SCRUM-120](https://steevessaillant.atlassian.net/browse/SCRUM-120) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | The AI that builds a story could weaken the tests and the coverage gate | `protect-checks.sh` refuses such a change. The first fix missed the npm commands, the architecture tests and code left out of the coverage | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| [SCRUM-121](https://steevessaillant.atlassian.net/browse/SCRUM-121) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | Merging a pull request closed the story's open bugs without a fix | The story stays open, and a Jira comment names the open subtasks | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| [SCRUM-122](https://steevessaillant.atlassian.net/browse/SCRUM-122) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | A criterion could show as proven by a test of another story | Only tests with the story's Jira key count | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
| [SCRUM-126](https://steevessaillant.atlassian.net/browse/SCRUM-126) | [SCRUM-102](https://steevessaillant.atlassian.net/browse/SCRUM-102) | A story whose pull request was already open could go back to **À faire**, and be built twice | The story is given back only if no pull request was opened | Fixed in [12](https://github.com/steevessaillant/full-sdlc-scheduler-app/pull/12) |
