# Installation

- [Part 1: run the project on Windows](#part-1-run-the-project-on-windows)
- [Part 2: run the pipeline on GitHub](#part-2-run-the-pipeline-on-github)

## Part 1: run the project on Windows

Written for Windows 11. Use PowerShell unless a step says Git Bash.

### 1. Install the tools

Run these one at a time. Click **Yes** when Windows asks for permission. If winget says a
package is already installed and has no upgrade, go on to the next one.

```powershell
winget install --id Git.Git --exact --source winget
```

```powershell
winget install --id Microsoft.DotNet.SDK.10 --exact --source winget
```

```powershell
winget install --id OpenJS.NodeJS.22 --exact --source winget
```

```powershell
winget install --id Microsoft.VisualStudioCode --exact --source winget
```

Step 4 checks the versions for you. Older .NET SDKs can stay installed.

Docker Desktop is needed too, for the integration tests (they start an empty SQL Server with
Testcontainers) and for `docker compose up`. Install it, start it, and check that `docker version` works:

```powershell
winget install --id Docker.DockerDesktop --exact --source winget
```

### 2. Get the code

```powershell
git clone https://github.com/steevessaillant/full-sdlc-scheduler-app C:\sources\ai\agentic\full-ci-cd\example\ghactions\full-sdlc-scheduler-app
```

```powershell
cd C:\sources\ai\agentic\full-ci-cd\example\ghactions\full-sdlc-scheduler-app
```

### 3. Open it in VS Code

1. Choose **File > Open Folder** and pick the folder that contains `Scheduler.sln`. Trust the authors if asked.
2. In Extensions (`Ctrl+Shift+X`), install **C# Dev Kit** by Microsoft.
3. Wait until the four checks in the **C# Doctor** tab are green. The first time takes several minutes.
4. In the file Explorer, expand **Solution Explorer** at the bottom to see the projects.

### 4. Set up, build and test

In VS Code, choose **Terminal > Run Task**, then a task. Start with **Setup**.

| Task | What it does | Script |
|---|---|---|
| **Setup** | Checks Git, .NET and Node, then installs the packages and the test browser | `scripts/setup.ps1` |
| **Build** | Builds and lints everything | `scripts/build.sh` |
| **Test** | Runs unit, integration, then end-to-end tests | `scripts/test.sh` |
| **Test report** | Opens one [Allure](docs/design/adrs/ADR-003-test-report.md) report for the tests you just ran. The pyramid is under **Report > Graphs** | `scripts/report.sh` |
| **Coverage report** | Shows which lines, branches and methods the unit and integration tests ran, for C# and TypeScript | `scripts/coverage.sh` |
| **Configure GitHub** | Applies the repository settings and stores the Jira token ([one-time setup](#one-time-setup), admin only) | `scripts/configure-github.sh` |
| **Build a story** | Starts the [pipeline that builds a Jira story](#build-a-story-with-one-command) on GitHub | `scripts/run-full-cicd.sh` |

If Setup reports a problem, it also prints the command that fixes it. Run Setup again after
pulling changes that add or update packages.

"No test is available" for `Domain.UnitTests` and `Application.UnitTests` is expected until
those layers have code.

The pipeline uses the same scripts. To run one in a terminal, use **Git Bash**:

| Script | What it does |
|---|---|
| `./scripts/test.sh unit` | Runs one layer: `unit`, `integration` or `e2e` |
| `./scripts/coverage.sh gate` | Checks that the unit tests cover at least [80% of the lines](docs/unit-test-standards.md#code-coverage) |
| `./scripts/prove-coverage-gate.sh` | Shows that the gate stops untested code |
| `./scripts/security-scan.sh` | Looks for known vulnerabilities in the NuGet and npm packages |

### 5. Run the application

#### The whole stack with Docker

Copy `.env.example` to `.env` (it is not committed; the password in the example is for development
only), then start the database, API and web app:

```bash
cp .env.example .env
docker compose up --build
```

A one-shot container publishes the `.dacpac` of `Scheduler.Database` to the SQL Server container, and
the API starts after it has succeeded. The web app is <http://localhost:8080> (nginx serves it and
passes `/api` on to the API). The API is <http://localhost:5214/health/live>. Stop with
`docker compose down --volumes`.

To check all of this in one command, which also removes what it started, use Git Bash:

```bash
bash scripts/compose-smoke.sh
```

#### Without Docker

The API needs the SQL Server connection string `ConnectionStrings:Scheduler` only when it uses the
database. Start it, then open <http://localhost:5214/swagger>:

```powershell
dotnet run --project src/Scheduler.Api
```

The web app, in a second terminal, then open the address it prints:

```powershell
cd src/scheduler-web; npm run dev
```

### Problems and fixes

| Problem | Fix |
|---|---|
| C# Doctor: "global.json needs an update" | You have an old version of the code. Run `git pull`; do not let the Doctor change the file |
| C# Doctor: "dotnetup bootstrap timed out" | Install the SDK with the winget command in step 1, then restart VS Code |
| `dotnet --version` fails or shows an old version | Close **every** VS Code window and reopen the folder |
| Setup: Node is too old, even after installing it | Close **every** VS Code window and reopen the folder. If it stays, run `where.exe node` to see which copy is used |
| No Solution Explorer | Install **C# Dev Kit**; the plain **C#** extension does not have it |
| A `.sh` script does not run | Use a Git Bash terminal, not PowerShell |
| Integration tests or `docker compose up` fail with a Docker error | Start Docker Desktop and wait until it says it is running |

## Part 2: run the pipeline on GitHub

Nothing to install: GitHub runs [`.github/workflows/ci.yml`](.github/workflows/ci.yml) on its own machines.

### Build a story with one command

In VS Code, choose **Terminal > Run Task > Build a story** and type the Jira key. Or in Git Bash:

```bash
./scripts/run-full-cicd.sh SCRUM-15
```

Without a key, it takes the next story **À faire** in the active sprint. It needs the
[one-time setup](#one-time-setup) below. The script starts
[`ai-developer.yml`](.github/workflows/ai-developer.yml) on GitHub and follows it. You can close
the terminal: the run goes on. It ends in one of three ways:

| Result | What you do |
|---|---|
| **Questions in Jira**: the story is not clear enough to build | Answer in a comment on the Jira issue, then run the command again. All the open questions are on [one page](https://steevessaillant.github.io/full-sdlc-scheduler-app/questions/) |
| **Pull request**: everything passed | Open it and click **Approve workflows to run**. Then [review and merge it](#see-a-run-approve-it-and-merge) as usual |
| **Failure**: the story goes back to **À faire**, with a link to the run in a Jira comment. If a test failed, there is also a bug under the story | Read the log, then run the command again |

**Functional coverage of the story** is in the pull request: each acceptance criterion, the test that
proves it, and ✅ only if that test ran and passed. ⚠️ means that there is no test, as for a document:
check it yourself. AI chooses the test, so check that it really proves the criterion. That is the
point of your review.

After the merge, the issue stays in **En cours de revue** while the pipeline runs on `main`. Its last job,
**Close the Jira issue**, moves the issue and its subtasks to **Terminé** when everything passed and the reports
are published. If the pipeline fails, the issue stays open and a Jira comment says why: re-run the failed jobs,
or fix the bug and then move the issue by hand. If a subtask is still **À faire** or **En cours**, such as a bug nobody fixed, the issue stays
open and a Jira comment names it.

### When the checks run

| Event | What runs |
|---|---|
| A pull request is opened or updated | Everything below |
| A merge to `main` | Everything except the AI review and the human approval |
| Every Monday at 05:17 UTC | Same as a merge, to catch newly published vulnerabilities |
| The end of **Build a story**, or **Run workflow** on the CI page | Same as a merge, without closing a Jira issue. It publishes the reports and the open questions again |

### What it does

1. **Build and lint**
2. **Unit**, then **integration**, then **end-to-end tests**. Each layer runs only if the previous one passed.
   The unit tests must also cover at least 80% of the lines.
3. **Reports** for all layers: tests, Gherkin scenarios and code coverage. Runs on `main` also publish the
   [test report](https://steevessaillant.github.io/full-sdlc-scheduler-app/), the
   [Cucumber report](https://steevessaillant.github.io/full-sdlc-scheduler-app/cucumber/), the
   [coverage report](https://steevessaillant.github.io/full-sdlc-scheduler-app/coverage/), and the
   [open questions](https://steevessaillant.github.io/full-sdlc-scheduler-app/questions/) from Jira (job **Open questions**). If Jira cannot be read, that page says so and the rest is still published.
4. **CVE scan** of the packages, and **CodeQL** on our own code.
5. **AI review**, which comments on the pull request.
6. **Quality gate**, which passes only if all of the above passed.
7. **Human approval**, which pauses the run until the reviewer approves it.

The reasons are in [ADR-002](docs/design/adrs/ADR-002-merge-gate.md).

### One-time setup

Only a repository admin can do this. First install the GitHub CLI and Claude Code, then
open a new terminal:

```powershell
winget install --id GitHub.cli --exact --source winget
```

```powershell
winget install --id Anthropic.ClaudeCode --exact --source winget
```

1. Sign in to GitHub:

   ```powershell
   gh auth login
   ```

2. Create a [Jira API token](https://id.atlassian.com/manage-profile/security/api-tokens), which the
   pipeline uses to read and move the stories. Choose **Create API token**, not the one with scopes, give it a name and an
   expiry date, then copy it.

3. In VS Code, choose **Terminal > Run Task > Configure GitHub**. It applies the repository settings: the
   branch rules on `main`, the reviewer, GitHub Pages, branch deletion after a merge, and pull requests
   opened by the pipeline. It also asks for the email of your Atlassian account and the Jira token, tries
   them on Jira, and stores them as the GitHub secrets `JIRA_EMAIL` and `JIRA_API_TOKEN`. Nothing shows
   while you paste the token. Run it again whenever the script changes. Or in Git Bash:

   ```bash
   ./scripts/configure-github.sh
   ```

   Once applied, a pull request can merge only if its branch or `main` contains the pipeline.

4. Create a token for the AI developer and the AI review. This needs a paid Claude plan. Copy the token it prints, because it is not saved anywhere:

   ```powershell
   claude setup-token
   ```

5. Store it on GitHub. Paste the token when asked, so it stays out of the command history:

   ```powershell
   gh secret set CLAUDE_CODE_OAUTH_TOKEN --repo steevessaillant/full-sdlc-scheduler-app
   ```

   The token lasts one year, then repeat steps 4 and 5. To use a Claude API key instead,
   store it as `ANTHROPIC_API_KEY`.

When the Jira token expires, repeat steps 2 and 3.

Never commit a token or paste it into an issue, a chat or a screenshot. This repository is public.

### See a run, approve it and merge

1. Open the pull request and look at the checks at the bottom, or open the
   [Actions tab](https://github.com/steevessaillant/full-sdlc-scheduler-app/actions).
2. If a check fails, click it to read the log. A failed test, or changes requested by the AI review, also
   become a bug in Jira, under the story. Download **allure-report**, or
   **coverage-report** if the coverage gate failed, under **Artifacts** on the run's page. Unzip it
   and open `index.html`.
   To try again without a new commit, choose **Re-run jobs > Re-run failed jobs**.
3. When the quality gate is green, the run waits. On the run's page, click **Review deployments**,
   tick **human-review**, and click **Approve and deploy**. Nothing is deployed; that is GitHub's
   wording for approving this step.
4. Back on the pull request, choose **Squash and merge**. GitHub deletes the branch.

A new push starts a new run, which needs a new approval.
