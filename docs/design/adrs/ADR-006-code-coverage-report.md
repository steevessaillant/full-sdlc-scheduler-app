---
id: "ADR-006"
title: "Code coverage report: Istanbul"
status: "accepted"
date: "2027-01-02"
focus_track: "quality"
supersedes: ""
superseded_by: ""
---

# ADR-006: Code coverage report: Istanbul

## Status
Accepted on 2027-01-02, when pull request 17 was merged.

## Context
We want one report for C# and TypeScript that shows lines, branches **and methods**. Our first tool,
ReportGenerator, shows method coverage only in its paid PRO version. The tests already measured the methods:
only the report hid them.

## Options
| Option | For | Against |
|---|---|---|
| **Istanbul** | Free (BSD), shows methods, already used by Vitest | Does not read C# results: needs a small conversion |
| ReportGenerator PRO | Nothing to change | Paid |
| LCOV (`genhtml`) | Free, shows methods | Made for Linux, awkward on Windows |

## Decision
We will make the report and the 80% gate with Istanbul, in `tests/code-coverage`.

- Coverlet still measures C#, now in its own JSON format, which keeps each method and each branch.
- `coverlet.mjs` converts that into Istanbul's format. It has its own tests.
- Vitest writes Istanbul's format itself.
- The gate stays on lines. A minimum for methods can be added once there is real code to measure.

## Consequences
- Method coverage is free, for both languages, at the same address as before.
- ReportGenerator and the list of .NET tools are gone.
- We maintain the conversion, about 70 lines.
- Coverlet does not count statements, so for C# the "Statements" column repeats the lines.
- Lambdas and property accessors count as methods, as they do in Istanbul for TypeScript.
