#!/usr/bin/env bash
# Reads and updates Jira for the pipeline. Needs curl, jq, JIRA_EMAIL and JIRA_API_TOKEN.
# Usage:
#   ./scripts/jira.sh next [SCRUM-15]         print that story, or the next one to do in the active sprint
#   ./scripts/jira.sh move SCRUM-15 "STATUS"  move the issue, after its subtasks
#   ./scripts/jira.sh comment SCRUM-15        add the text on standard input as a comment
#   ./scripts/jira.sh bug SCRUM-15 "TITLE"    create a bug under the issue, described on standard input
#   ./scripts/jira.sh label SCRUM-15 add question   add or remove a label
#   ./scripts/jira.sh questions              print the open tickets with the label "question", as JSON
set -euo pipefail
SITE="${JIRA_SITE:-https://steevessaillant.atlassian.net}"
if [ -z "${JIRA_EMAIL:-}" ] || [ -z "${JIRA_API_TOKEN:-}" ]; then
  echo "::error::JIRA_EMAIL or JIRA_API_TOKEN is missing. Run ./scripts/configure-github.sh (see install.md)."
  exit 1
fi >&2

api() { # METHOD PATH [curl options]
  local answer
  if answer=$(curl --silent --show-error --fail-with-body --max-time 30 --retry 3 \
    --user "$JIRA_EMAIL:$JIRA_API_TOKEN" --header 'Content-Type: application/json' \
    --request "$1" "$SITE/rest/api/2/$2" "${@:3}"); then
    printf %s "$answer"
    return
  fi
  # Jira also says that an issue does not exist when it does not accept the email or the token.
  echo "::error::Jira refused $1 ${2%%\?*}: $(jq -r '[.errorMessages[]?, .errors[]?] | join(" ")' <<<"$answer" 2>/dev/null)" \
    "If that issue exists, store the Jira email and token again with ./scripts/configure-github.sh (see install.md)." >&2
  return 1
}

# Prints nothing when there is no story to do.
next() {
  local key="${1:-}"
  if [ -z "$key" ]; then
    key=$(api GET search/jql --get --data maxResults=1 --data fields=key --data-urlencode \
      'jql=project = SCRUM AND sprint in openSprints() AND status = "À faire" AND issuetype not in subTaskIssueTypes() ORDER BY rank' |
      jq -r '.issues[0].key // empty')
  fi
  [ -n "$key" ] || return 0
  api GET "issue/$key?fields=summary,description,status,comment" | jq -r '
    if .fields.status.name == "Terminé" then error("\(.key) is already done") else . end
    | "# \(.key): \(.fields.summary)\n\n\(.fields.description // "No description.")\n\n## Comments\n",
      (.fields.comment.comments[] | "**\(.author.displayName), \(.created[:10]):** \(.body)\n")'
}

# An issue that is Terminé stays Terminé. An issue with a subtask that is not even in review cannot
# become Terminé: a comment says which subtask is open.
move() {
  local issue status open subtask transition
  issue=$(api GET "issue/$1?fields=status,subtasks")
  status=$(jq -r .fields.status.name <<<"$issue")
  if [ "$status" = "$2" ] || [ "$status" = "Terminé" ]; then return; fi
  if [ "$2" = "Terminé" ]; then
    open=$(jq -r '[.fields.subtasks[] | select(.fields.status.name | IN("En cours de revue", "Terminé") | not) | .key] | join(", ")' <<<"$issue")
    if [ -n "$open" ]; then
      comment "$1" <<<"Merged, but not closed: these subtasks are still open: $open."
      echo "::warning::$1 stays open, because of $open."
      return
    fi
  fi
  for subtask in $(jq -r '.fields.subtasks[].key' <<<"$issue"); do move "$subtask" "$2"; done

  transition=$(api GET "issue/$1/transitions" |
    jq --arg to "$2" '[.transitions[] | select(.to.name == $to)][0] // error("no transition to \($to)") | {transition: {id}}')
  api POST "issue/$1/transitions" --data "$transition"
  echo "$1: $2"
}

comment() {
  jq -Rs '{body: .}' | api POST "issue/$1/comment" --data @- >/dev/null
}

# If the same bug is still open, adds a comment to it instead.
bug() {
  local text story open
  text=$(cat)
  story=$(api GET "issue/$1?fields=assignee,subtasks")
  open=$(jq -r --arg title "$2" '
    [.fields.subtasks[] | select(.fields.summary == $title and .fields.status.name != "Terminé") | .key][0] // empty' <<<"$story")
  if [ -n "$open" ]; then
    comment "$open" <<<"$text"
    echo "$open: found again"
    return
  fi
  jq --arg title "$2" --arg text "$text" '{fields: {
      project: {key: "SCRUM"}, issuetype: {name: "Subtask"}, parent: {key}, labels: ["bug"],
      summary: $title, description: $text, assignee: {id: .fields.assignee.accountId}}}' <<<"$story" |
    api POST issue --data @- | jq -r '"\(.key): created"'
}

label() { # KEY add|remove LABEL
  jq -n --arg action "$2" --arg label "$3" '{update: {labels: [{($action): $label}]}}' | api PUT "issue/$1" --data @-
}

# The text of each ticket that can hold questions: its description, and the last questions of the pipeline.
questions() {
  local keys key
  keys=$(api GET search/jql --get --data maxResults=100 --data fields=key --data-urlencode \
    'jql=project = SCRUM AND labels = question AND statusCategory != Done ORDER BY key' | jq -r '.issues[].key')
  for key in $keys; do
    api GET "issue/$key?fields=summary,description,parent,comment" || exit 1
  done | jq -s 'map({
    key, title: .fields.summary, feature: (.fields.parent.fields.summary // ""),
    description: (.fields.description // ""),
    asked: ([.fields.comment.comments[].body | select(startswith("The pipeline cannot build this story yet"))] | last // "")})'
}

case "${1:-}" in
  next | move | comment | bug | label | questions) "$@" ;;
  *) grep '^#  ' "$0" | cut -c5- >&2; exit 2 ;;
esac
