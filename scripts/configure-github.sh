#!/usr/bin/env bash
# Applies the GitHub settings that the pipeline relies on. Safe to re-run.
# Requires the GitHub CLI, signed in as a repository admin (gh auth login).
# Usage: ./scripts/configure-github.sh [reviewer]   (default: steevessaillant)
set -euo pipefail

REPO=steevessaillant/full-sdlc-scheduler-app
REVIEWER="${1:-steevessaillant}"
RULESET="Protect main"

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

# Asked only once. To replace one later: gh secret set NAME --repo REPO
secrets=$(gh secret list --repo "$REPO" --json name --jq '.[].name')
for name in JIRA_EMAIL JIRA_API_TOKEN; do
  if grep -qx "$name" <<<"$secrets"; then continue; fi
  read -rsp "$name (hidden while you paste it, then Enter): " value
  echo
  printf %s "$value" | gh secret set "$name" --repo "$REPO"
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
