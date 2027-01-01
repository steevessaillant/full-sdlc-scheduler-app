---
id: "ADR-001"
title: "Layered, multi-project solution"
status: "proposed"
date: "2027-01-01"
focus_track: "quality"
supersedes: ""
superseded_by: ""
---

# ADR-001: Layered, multi-project solution

## Status
Proposed. Accepted when the SCRUM-40 pull request is approved and merged.

## Context
The first scaffold put all the C# code in one API project with one test project. That does
not reflect how a team works, and it hides the subject of this repository: each layer of
the test pyramid needs a clear target.

## Decision
We will use one solution with a project per layer.

| Project | Responsibility | May reference |
|---|---|---|
| `Scheduler.Domain` | Entities and business rules | nothing |
| `Scheduler.Contracts` | API request and response types | nothing |
| `Scheduler.Application` | Use cases, and interfaces for what they need | Domain |
| `Scheduler.Infrastructure` | Database access, email | Application |
| `Scheduler.Api` | HTTP endpoints and startup wiring | Application, Contracts, Infrastructure |
| `Scheduler.Worker` | Background jobs such as reminders | Application, Infrastructure |
| `Scheduler.Database` | SQL Server schema, built into a `.dacpac` | nothing |
| `scheduler-web` | React and TypeScript front end | nothing |

```mermaid
flowchart TD
    Api --> Application
    Api --> Contracts
    Api -. "startup wiring" .-> Infrastructure
    Worker --> Application
    Worker -. "startup wiring" .-> Infrastructure
    Infrastructure --> Application
    Application --> Domain
```

- `Scheduler.ArchitectureTests` enforces the reference rules.
- The database project owns the schema. EF Core maps to it and does not generate migrations.
- End-to-end tests use Playwright with TypeScript, in `tests/e2e`.

## Consequences
- Business rules can be unit tested without a database or a web server.
- Each pyramid layer has its own test project, so CI can run the layers as separate stages.
- There are more projects to maintain, and API types must be mapped to domain types.
- Deployments publish a `.dacpac` instead of running EF Core migrations. Stories that
  mention migrations (SCRUM-11, SCRUM-14, SCRUM-34) need rewording.
- SQL Server becomes harder to replace, because the schema is written for it.
