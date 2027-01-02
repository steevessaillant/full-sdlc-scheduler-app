#!/usr/bin/env bash
# Makes the page of the questions that wait for the owner: every open Jira ticket with the label "question".
# It never fails because of Jira, so that the other reports are still published. Needs node and the same as jira.sh.
# Usage: ./scripts/questions-page.sh [FOLDER]   (default: TestResults/questions)
set -euo pipefail
scripts="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
folder="${1:-$scripts/../TestResults/questions}"
mkdir -p "$folder"

if ! tickets=$("$scripts/jira.sh" questions); then
  echo "::warning::Jira could not be read, so the page of open questions could not be updated."
  tickets=null
fi
node "$scripts/questions-page.mjs" <<<"$tickets" >"$folder/index.html"
echo "Questions: $folder/index.html"
