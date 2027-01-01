# full-sdlc-scheduler-app

An appointment scheduler (React + TypeScript, C# ASP.NET Core 8 API, SQL Server) built as a
**teaching project for test automation**. The app is only a vehicle: the emphasis is the
test pyramid and the CI/CD pipeline (GitHub Actions). See [notes.md](notes.md).

## Clone locally (Windows)

The project lives at `C:\sources\ai\agentic\full-ci-cd\example\ghactions`:

```powershell
git clone https://github.com/steevessaillant/full-sdlc-scheduler-app C:\sources\ai\agentic\full-ci-cd\example\ghactions
cd C:\sources\ai\agentic\full-ci-cd\example\ghactions
```

## Prerequisites

- .NET SDK 8
- Node 20 or later
- Docker (planned: SQL Server and integration tests)
- Git Bash or WSL to run the bash scripts in `scripts/`

## Recreate the skeleton

Everything in this repo is created by a script (see `scripts/`):

```bash
./scripts/scaffold.sh
```

Commands to build and test are in [CLAUDE.md](CLAUDE.md).
