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

Docker is not needed yet. It will be when the SQL Server tests arrive.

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
| **Coverage report** | Shows which lines the unit and integration tests ran, for C# and TypeScript | `scripts/coverage.sh` |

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

The API, then open <http://localhost:5214/swagger>:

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

## Part 2: run the pipeline on GitHub

Nothing to install: GitHub runs [`.github/workflows/ci.yml`](.github/workflows/ci.yml) on its own machines.

### When it runs

| Event | What runs |
|---|---|
| A pull request is opened or updated | Everything below |
| A merge to `main` | Everything except the AI review and the human approval |
| Every Monday at 05:17 UTC | Same as a merge, to catch newly published vulnerabilities |

### What it does

1. **Build and lint**
2. **Unit**, then **integration**, then **end-to-end tests**. Each layer runs only if the previous one passed.
   The unit tests must also cover at least 80% of the lines.
3. **Reports** for all layers: tests and code coverage. Runs on `main` also publish the
   [test report](https://steevessaillant.github.io/full-sdlc-scheduler-app/) and the
   [coverage report](https://steevessaillant.github.io/full-sdlc-scheduler-app/coverage/).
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

2. In **Git Bash**, apply the repository settings: the branch rules on `main`, the reviewer, GitHub Pages,
   and branch deletion after a merge. Run it again whenever the script changes.

   ```bash
   ./scripts/configure-github.sh
   ```

   Once applied, a pull request can merge only if its branch or `main` contains the pipeline.

3. Create a token for the AI review. This needs a paid Claude plan. Copy the token it prints, because it is not saved anywhere:

   ```powershell
   claude setup-token
   ```

4. Store it on GitHub. Paste the token when asked, so it stays out of the command history:

   ```powershell
   gh secret set CLAUDE_CODE_OAUTH_TOKEN --repo steevessaillant/full-sdlc-scheduler-app
   ```

   The token lasts one year, then repeat steps 3 and 4. To use a Claude API key instead,
   store it as `ANTHROPIC_API_KEY`.

Never commit a token or paste it into an issue, a chat or a screenshot. This repository is public.

### See a run, approve it and merge

1. Open the pull request and look at the checks at the bottom, or open the
   [Actions tab](https://github.com/steevessaillant/full-sdlc-scheduler-app/actions).
2. If a check fails, click it to read the log. Download **allure-report**, or
   **coverage-report** if the coverage gate failed, under **Artifacts** on the run's page. Unzip it
   and open `index.html`.
   To try again without a new commit, choose **Re-run jobs > Re-run failed jobs**.
3. When the quality gate is green, the run waits. On the run's page, click **Review deployments**,
   tick **human-review**, and click **Approve and deploy**. Nothing is deployed; that is GitHub's
   wording for approving this step.
4. Back on the pull request, choose **Squash and merge**. GitHub deletes the branch.

A new push starts a new run, which needs a new approval.
