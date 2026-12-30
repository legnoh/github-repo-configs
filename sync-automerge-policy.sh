#!/bin/bash

set -euo pipefail

owner=${GITHUB_OWNER:?}
policy_name='Allow pull_request_target for automerge'
workflow_path='.github/workflows/automerge.yml'

# Match the GitHub UI's allowed event list for a newly created event policy.
policy=$(jq -n --arg name "$policy_name" --arg path "$workflow_path" '{
  name: $name,
  enforcement: "active",
  conditions: {workflow_path: {include: [$path], exclude: []}},
  rules: [{
    type: "restrict_action_events",
    parameters: {allowed_events: [
      "branch_protection_rule", "check_run", "check_suite", "create", "delete",
      "deployment", "deployment_status", "discussion", "discussion_comment",
      "fork", "gollum", "image_version", "issue_comment", "issues", "label",
      "merge_group", "milestone", "page_build", "project", "project_card",
      "project_column", "public", "pull_request", "pull_request_review",
      "pull_request_review_comment", "pull_request_target", "push",
      "registry_package", "release", "repository_dispatch", "schedule",
      "status", "watch", "workflow_call", "workflow_dispatch", "workflow_run"
    ]}
  }]
}')

repos=$(jq -r '.repos[] | select(.topics | index("no-automerge") | not) | .name' repos.auto.tfvars.json)
while IFS= read -r repo; do
  [[ -n "$repo" ]] || continue
  endpoint="/repos/${owner}/${repo}/actions/policies"
  matches=$(gh api --paginate "$endpoint" | jq -s --arg name "$policy_name" '
    [.[].policies[] | select(.name == $name)]
  ')

  case $(jq 'length' <<< "$matches") in
    0)
      gh api --silent --method POST "$endpoint" --input - <<< "$policy"
      echo "${repo}: created automerge policy"
      ;;
    1)
      id=$(jq -r '.[0].id' <<< "$matches")
      current=$(gh api "${endpoint}/${id}" | jq '{name, enforcement, conditions, rules}')
      if jq -e --argjson desired "$policy" '
        .rules[].parameters.allowed_events |= sort |
        ($desired | .rules[].parameters.allowed_events |= sort) == .
      ' <<< "$current" > /dev/null; then
        continue
      fi
      gh api --silent --method PUT "${endpoint}/${id}" --input - <<< "$policy"
      echo "${repo}: updated automerge policy"
      ;;
    *)
      echo "${repo}: multiple policies named '${policy_name}'" >&2
      exit 1
      ;;
  esac
done <<< "$repos"
