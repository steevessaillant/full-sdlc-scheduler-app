# Unit test standards

Unit tests are the base of the test pyramid: many, fast, and close to the business rules.
Target mix: about **70% unit, 20% integration, 10% end-to-end**. It is a target, not a gate.

## The rules

1. **One behaviour per test**, and its name says which one: `Rejects_an_appointment_that_ends_before_it_starts`.
2. **No input or output.** No database, network, file, clock or waiting. Code that needs the time or
   stored data gets it through an interface, and the test passes a fake.
3. **Milliseconds, not seconds.** The Allure report shows each test's duration. The first test of a
   project is slower, because it loads the tools.
4. **Check the result, not the steps.** Use a fake to supply data, and check calls on it only when the
   call is the behaviour, such as sending a reminder.
5. **Test through the public class or component**, as its users do.
6. **Add the Allure labels** (epic, feature, story, Jira issue), as the existing tests do.

## The tools

| | C# | TypeScript |
|---|---|---|
| Runner | xUnit | Vitest |
| Checks | AwesomeAssertions: `result.Should().Be(5)` | `expect(result).toBe(5)` |
| Fakes | NSubstitute, in `Application.UnitTests` only | `vi.fn()` |
| Components | none | React Testing Library |

`Domain` depends on nothing, so its tests need no fakes.

`UnitTestStandardsTests` enforces part of rule 2: a unit test project can reference only the layer it
tests, and no package that reaches a database or a server. The review checks the rest.

## Code coverage

`scripts/test.sh` measures it, and `scripts/coverage.sh` shows it.

| | The gate | The report |
|---|---|---|
| Counts | Unit tests only | Unit and integration tests |
| Covers | `Domain` and `Application` together, and the web app separately | All C# code and the web app |
| Result | Under **80%** of lines, the pull request cannot merge | Lines, branches and methods (called "functions"). Red: no test runs it. Yellow: a branch is missing |

- A file without any test counts as 0%, so new code cannot hide.
- The report is made with Istanbul ([ADR-006](design/adrs/ADR-006-code-coverage-report.md)).
- Left out of the gate: `DependencyInjection` classes, which only connect the parts and are checked by
  integration tests, and the web app's start-up file, `main.tsx`.
- While `Domain` and `Application` contain no code, the gate says "nothing to measure yet".

### How to read the report

The first page shows each part of the app. Click one to see its files, then its lines:

![Sample code: an untested method in red, a half-tested if in yellow](images/coverage-file.png)

This is sample code, made for the picture. `NeverCalled()` is red because no test runs it. The `if` is yellow
because the tests took only one of its two ways. `1x` means that the line ran once.

`scripts/prove-coverage-gate.sh` proves that the gate works: it adds untested code to a temporary copy
and expects the gate to stop it. The pipeline runs it every week.

High code coverage does not mean that the requirements are met. That is functional coverage:
see [coverage_improvement_plan.md](../coverage_improvement_plan.md).
