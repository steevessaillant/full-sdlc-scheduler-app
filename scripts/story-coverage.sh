#!/usr/bin/env bash
# Functional coverage of one story: shows each acceptance criterion with the test that proves it.
# A criterion is proven only if that test carries the story's Jira key, was in the last test run, and all
# its cases passed.
# Needs jq. Input: [{"criterion": "...", "test": "name of the test, or empty", "note": "..."}]
# Usage: ./scripts/story-coverage.sh SCRUM-15 < criteria.json
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

criteria=$(jq 'if length > 0 then . else error("the story has no acceptance criteria") end')
find TestResults/allure-results -name '*-result.json' -exec cat {} + |
  jq -rs --arg story "${1:?the Jira key of the story}" --argjson criteria "$criteria" '
    (map(select(any(.links[]?; .url | endswith("/" + $story))))
      | group_by(.name) | map({key: .[0].name, value: {
      passed: all(.status == "passed"),
      layer: ([.[0].labels[] | select(.name == "layer") | .value][0] // "")
    }}) | from_entries) as $tests
    | $criteria
    | map(. + ($tests[.test] // {passed: false, layer: ""}))
    | "**Functional coverage: \(map(select(.passed)) | length) of \(length) criteria proven by a test**\n",
      "| | Acceptance criterion | Test | Layer |",
      "|---|---|---|---|",
      (.[] | map_values(strings |= (gsub("\\s*\n\\s*"; " ") | gsub("\\|"; "\\|")))
        | if .passed then "| ✅ | \(.criterion) | `\(.test)` | \(.layer) |"
          elif .test != "" then "| ❌ | \(.criterion) | `\(.test)` did not run, did not pass, or does not carry the key \($story) | |"
          else "| ⚠️ | \(.criterion) | No test, check it yourself. \(.note) | |" end)'
