#!/usr/bin/env bash
# Starts the pipeline that builds a Jira story with AI, and follows it until it ends.
# The work happens on GitHub Actions: see .github/workflows/ai-developer.yml.
# Needs only the GitHub CLI, signed in (gh auth login).
# Usage: ./scripts/run-full-cicd.sh [SCRUM-15]   (default: the next story to do in the active sprint)
set -euo pipefail

export GH_REPO=steevessaillant/full-sdlc-scheduler-app
WORKFLOW=ai-developer.yml
story="${1:-}"

if [ -n "$story" ] && ! [[ "$story" =~ ^SCRUM-[0-9]+$ ]]; then
  echo "Usage: $0 [SCRUM-15]" >&2
  exit 2
fi
command -v gh >/dev/null || { echo "Install the GitHub CLI first: winget install --id GitHub.cli --exact --source winget" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Sign in to GitHub first: gh auth login" >&2; exit 1; }

latest_run() {
  gh run list --workflow "$WORKFLOW" --event workflow_dispatch --limit 1 --json databaseId --jq '.[0].databaseId // 0'
}

before=$(latest_run)
gh workflow run "$WORKFLOW" --ref main -f story="$story"

# GitHub needs a few seconds to create the run.
for _ in {1..30}; do
  sleep 2
  run=$(latest_run)
  [ "$run" = "$before" ] || break
done
[ "$run" != "$before" ] || { echo "The run did not start. See https://github.com/$GH_REPO/actions" >&2; exit 1; }

echo "Following https://github.com/$GH_REPO/actions/runs/$run"
echo "Ctrl+C stops following, not the run."
result=0
gh run watch "$run" --compact --interval 15 --exit-status || result=$?
gh run view "$run" # its annotations give the result: a pull request, or questions in Jira
exit "$result"
