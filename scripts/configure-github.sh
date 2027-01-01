#!/usr/bin/env bash
# Applies the GitHub settings that the pipeline relies on. Safe to re-run.
# Requires the GitHub CLI, signed in as a repository admin (gh auth login).
# Run it in VS Code with Terminal > Run Task > Configure GitHub, or from Git Bash:
#   ./scripts/configure-github.sh [reviewer]   (default: steevessaillant)
set -euo pipefail

REPO=steevessaillant/full-sdlc-scheduler-app
REVIEWER="${1:-steevessaillant}"
RULESET="Protect main"
JIRA="${JIRA_SITE:-https://steevessaillant.atlassian.net}"

command -v gh >/dev/null || { echo "Install the GitHub CLI first: winget install --id GitHub.cli --exact --source winget. Then close VS Code and open it again." >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Sign in to GitHub first: gh auth login" >&2; exit 1; }

echo "Deleting branches after merge, squash merge only"
gh api -X PATCH "repos/$REPO" --silent \
  -F delete_branch_on_merge=true -F allow_squash_merge=true \
  -F allow_merge_commit=false -F allow_rebase_merge=false

echo "Requiring $REVIEWER to approve in the human-review environment"
# Self-review stays allowed: a sole maintainer could otherwise never merge.
reviewer_id=$(gh api "users/$REVIEWER" --jq .id)
gh api -X PUT "repos/$REPO/environments/human-review" --silent --input - <<JSON
{
  "reviewers": [{ "type": "User", "id": $reviewer_id }],
  "prevent_self_review": false,
  "can_admins_bypass": false,
  "deployment_branch_policy": null
}
JSON

echo "Letting the AI developer workflow open pull requests"
gh api -X PUT "repos/$REPO/actions/permissions/workflow" --silent \
  -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true

jira_status() { # PATH: the HTTP status that Jira answers to this email and token, 000 if it does not answer
  curl --silent --output /dev/null --write-out '%{http_code}' --max-time 30 \
    --user "$email:$token" "$JIRA/rest/api/2/$1" || true
}

# GitHub never shows a secret again, so Jira tries the email and the token before they are stored.
echo "Storing the email and the API token that the pipeline uses in Jira"
secrets=$(gh secret list --repo "$REPO" --json name --jq '.[].name')
keep=""
if grep -qx JIRA_EMAIL <<<"$secrets" && grep -qx JIRA_API_TOKEN <<<"$secrets"; then
  keep=" (only Enter: keep the email and the token already stored)"
fi
while true; do
  read -rp "  Email of your Atlassian account$keep: " email
  email=${email//[[:space:][:cntrl:]]/}
  if [ -z "$email" ] && [ -n "$keep" ]; then break; fi
  read -rsp "  Jira API token (nothing shows while you paste it, then Enter): " token
  token=${token//[[:space:][:cntrl:]]/}
  echo "${#token} characters"

  account=$(jira_status myself)
  project=$(jira_status project/SCRUM)
  if [ "$account" = 200 ] && [ "$project" = 200 ]; then
    printf %s "$email" | gh secret set JIRA_EMAIL --repo "$REPO"
    printf %s "$token" | gh secret set JIRA_API_TOKEN --repo "$REPO"
    echo "  Jira accepts them."
    break
  elif [ "$account" = 200 ]; then
    echo "  Jira knows this account, but it cannot open the project SCRUM (HTTP $project). Use the account that can."
  elif [ "$account" = 000 ]; then
    echo "  Jira did not answer. Check your internet connection."
  else
    echo "  Jira refuses this email or this token (HTTP $account). Check the email, and that the token was made"
    echo "  with \"Create API token\", not \"with scopes\": https://id.atlassian.com/manage-profile/security/api-tokens"
  fi
  echo "  Nothing was stored. Try again, or press Ctrl+C to stop."
done

echo "Publishing the test report with GitHub Pages"
if gh api "repos/$REPO/pages" --silent 2>/dev/null; then method=PUT; else method=POST; fi
gh api -X "$method" "repos/$REPO/pages" --silent -f build_type=workflow

echo "Protecting main"
# 15368 is the GitHub Actions app: no other app can report these checks.
id=$(gh api "repos/$REPO/rulesets" --jq ".[] | select(.name == \"$RULESET\") | .id")
if [ -n "$id" ]; then method=PUT; path="rulesets/$id"; else method=POST; path=rulesets; fi
gh api -X "$method" "repos/$REPO/$path" --silent --input - <<JSON
{
  "name": "$RULESET",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "bypass_actors": [],
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request", "parameters": {
      "required_approving_review_count": 0,
      "dismiss_stale_reviews_on_push": true,
      "require_code_owner_review": false,
      "require_last_push_approval": false,
      "required_review_thread_resolution": false,
      "allowed_merge_methods": ["squash"] } },
    { "type": "required_status_checks", "parameters": {
      "strict_required_status_checks_policy": false,
      "required_status_checks": [
        { "context": "Quality gate", "integration_id": 15368 },
        { "context": "Human approval", "integration_id": 15368 }] } },
    { "type": "code_scanning", "parameters": {
      "code_scanning_tools": [{
        "tool": "CodeQL",
        "alerts_threshold": "errors",
        "security_alerts_threshold": "high_or_higher" }] } }
  ]
}
JSON

echo "Done: https://github.com/$REPO/settings/rules"
