---
id: "ADR-005"
title: "One requirements catalogue, with permanent IDs"
status: "accepted"
date: "2027-01-02"
focus_track: "testing"
supersedes: ""
superseded_by: ""
---

# ADR-005: One requirements catalogue, with permanent IDs

## Status
Accepted on 2027-01-02, when pull request 16 was merged.

## Context
Functional coverage shows which promised behaviours a test proves. Jira criteria cannot be used directly:
one criterion often holds several rules, and its text or position can change. A test needs an exact
behaviour to point to, with a name that never changes.

## Options
| Option | For | Against |
|---|---|---|
| **One YAML file in Git** | Reviewed in pull requests, versioned with the tests, readable | Copied from Jira, so it can become outdated |
| Jira criteria, by position | Nothing to copy | Reordering a story moves a test to the wrong rule |
| Xray in Jira | Made for this | A paid app, and the pipeline would depend on it |

## Decision
`docs/requirements/catalogue.yml` lists the features and every requirement. One requirement is one behaviour.
Each feature has its `id`, its `name` and its `epic` in Jira: one feature is one epic
([methodology](../../../methodology.md), added on 2027-01-02 by SCRUM-140).

| Field | Meaning | Values |
|---|---|---|
| `id` | Permanent name, given once | The story, then `-AC` and a number: `SCRUM-15-AC2` |
| `story` | The Jira story | `SCRUM-15` |
| `feature` | A feature from the top of the file | `FR-004` |
| `text` | The behaviour, in one sentence | |
| `layers` | The test layers that must prove it | `unit`, `integration`, `e2e` |
| `verify` | How it is proven | `test`, or `review` for what a test cannot prove (then no `layers`) |
| `status` | Where it stands | `proposed`, `approved` (signed off by the owner), `retired` |
| `source` | Where the rule is written | An `id` from `business_rules_sources_list.md` |
| `source_ref` | The exact place | `SCRUM-15, criterion 2` |
| `quote` | The source's exact words | |

- The number in an ID is not the position in Jira: `source_ref` gives that.
- An ID is never removed or used again. A requirement that is no longer wanted becomes `retired`.
- Nothing is invented. What the source does not say becomes a question for the owner.
- `scripts/check-requirements.sh` checks these rules, and compares the IDs with the previous version. CI runs
  it in the unit test job.
- The AI that builds a story cannot change the catalogue or its check (`protect-checks.sh`).

## Consequences
- Tests can name the requirements they prove (SCRUM-39), and a report can show the ones without a test (SCRUM-51).
- The quote shows what the source said. SCRUM-55 compares it with Jira to find changes.
- The check cannot tell whether a requirement says the same as its quote. That is the owner's sign-off.
