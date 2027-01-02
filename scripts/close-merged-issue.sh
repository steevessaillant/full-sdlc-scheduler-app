#!/usr/bin/env bash
# After a merge, moves the Jira issue to Terminé, but only if the whole pipeline on main passed.
# Otherwise the issue stays in review, and a comment says why. Used by ci.yml. Needs the same as jira.sh.
# Usage: NEEDS='{"publish-report": {"result": "success"}}' ./scripts/close-merged-issue.sh "SCRUM-15: title" RUN_URL
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

key=$(grep -oE '^SCRUM-[0-9]+' <<<"$1") || { echo "The pull request has no Jira issue."; exit 0; }
failed=$(jq -r 'to_entries | map(select(.value.result != "success") | "\(.key): \(.value.result)") | join(", ")' <<<"$NEEDS")
if [ -n "$failed" ]; then
  ./scripts/jira.sh comment "$key" <<<"Merged, but not closed: the pipeline on main did not pass ($failed). Run: $2"
  echo "::warning::$key stays open, because the pipeline on main did not pass ($failed)."
else
  ./scripts/jira.sh move "$key" "Terminé"
fi
