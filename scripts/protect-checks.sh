#!/usr/bin/env bash
# Fails if the staged change touches what decides whether the checks pass, so that AI cannot weaken
# them (see ai-developer.yml). It compares with the last commit. Needs jq.
# Usage: git add --all && bash <(git show HEAD:scripts/protect-checks.sh)   (the version AI did not change)
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

protected=(
  .github .nvmrc global.json Directory.Build.props
  scripts/{build,test,coverage,story-coverage,failed-tests,protect-checks,check-requirements,jira,close-merged-issue}.sh
  src/scheduler-web/vite.config.ts
  tests/Directory.Build.props tests/e2e/playwright.config.ts tests/Scheduler.ArchitectureTests
  tests/Scheduler.Api.IntegrationTests/{Gherkin,reqnroll.json}
  tests/code-coverage tests/requirements docs/requirements/catalogue.yml
)

touched() {
  git diff --cached --name-only -- "${protected[@]}"
  # A package.json may get new packages, but the commands that the checks run stay the same.
  local file
  for file in $(git diff --cached --name-only --diff-filter=a -- '*package.json'); do
    [ "$(git show "HEAD:$file" | jq -S .scripts)" = "$(git show ":$file" | jq -S .scripts)" ] || echo "$file (scripts)"
  done
  # A scenario cannot be skipped, retried, or expected to fail.
  git diff --cached --name-only -G '@([iI]gnore|skip|fixme|fail|only|retries)' -- '*.feature'
  # Code cannot be left out of the coverage.
  git diff --cached --name-only -G 'ExcludeFromCodeCoverage|(v8|c8|istanbul) ignore' -- src tests
}

files=$(touched | sort -u)
if [ -n "$files" ]; then
  echo "::error::AI changed what decides whether the checks pass: ${files//$'\n'/, }"
  exit 1
fi
