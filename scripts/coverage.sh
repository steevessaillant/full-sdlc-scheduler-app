#!/usr/bin/env bash
# Shows and checks the code coverage that scripts/test.sh measured. Run the tests first.
# Usage: ./scripts/coverage.sh [--no-open]   builds one readable report for C# and TypeScript, all layers
#        ./scripts/coverage.sh gate          fails if the unit tests cover less than 80% of the lines
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

MINIMUM=80

report() { # <target directory> <report type> <coverage files> [option...]
  dotnet reportgenerator "-targetdir:$1" "-reporttypes:$2" "-reports:$3" -verbosity:Warning "${@:4}"
}

# Checks one part of the code against the minimum, using its unit test results only.
check() { # <name> <folder> <folder of test results>...
  local name="$1" out="TestResults/coverage-gate/$2" folder file files="" covered coverable result
  for folder in "${@:3}"; do
    # A missing result must never look like a pass.
    file=$(find "TestResults/$folder" -name '*cobertura*.xml' 2>/dev/null | head -n 1 || true)
    if [ -z "$file" ]; then
      echo "No coverage result for $folder. Run ./scripts/test.sh unit first." >&2
      exit 1
    fi
    files+="$file;"
  done

  # DependencyInjection classes only connect the parts; the integration tests check them.
  report "$out" TextSummary "${files%;}" "-classfilters:-*.DependencyInjection"
  covered=$(sed -n 's/^ *Covered lines: *//p' "$out/Summary.txt")
  coverable=$(sed -n 's/^ *Coverable lines: *//p' "$out/Summary.txt")

  if [ "$coverable" -eq 0 ]; then
    result="nothing to measure yet"
  elif [ $((covered * 100)) -ge $((coverable * MINIMUM)) ]; then
    result="pass"
  else
    result="FAIL"
    failed=1
    sed -n '/^ *Total methods/,$p' "$out/Summary.txt" | sed 1d # the coverage of each class
  fi
  table+="| $name | $covered of $coverable | $MINIMUM% | $result |"$'\n'
}

dotnet tool restore >/dev/null

case "${1:-}" in
  gate)
    failed=0
    table=$'| Unit test coverage | Lines | Minimum | Result |\n|---|---|---|---|\n'
    check "C# business rules (Domain, Application)" csharp Scheduler.Domain.UnitTests Scheduler.Application.UnitTests
    check "Web app" web scheduler-web
    echo "$table" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
    if [ "$failed" -ne 0 ]; then
      echo "Too few lines are tested. Run ./scripts/coverage.sh to see them in red." >&2
      exit 1
    fi
    ;;
  "" | --no-open)
    if [ -z "$(find TestResults -name '*cobertura*.xml' 2>/dev/null | head -n 1)" ]; then
      echo "No coverage results yet. Run ./scripts/test.sh first." >&2
      exit 1
    fi
    page=TestResults/coverage-report/index.html
    rm -rf TestResults/coverage-report
    # dotnet test saves each result twice; the second copy is in a deeper folder.
    report TestResults/coverage-report Html \
      'TestResults/*/*/coverage.cobertura.xml;TestResults/*/cobertura-coverage.xml' "-title:Code coverage, all test layers"
    echo "Report: $page"
    if [ "${1:-}" != "--no-open" ]; then
      case "$(uname -s)" in
        MINGW* | MSYS*) explorer.exe "$(cygpath -w "$page")" || true ;; # explorer returns 1 even when it works
        Darwin) open "$page" ;;
        *) xdg-open "$page" ;;
      esac
    fi
    ;;
  *) echo "Usage: $0 [gate|--no-open]" >&2; exit 2 ;;
esac
