provider "restapi" {
  uri                  = "https://api.github.com"
  write_returns_object = true
  headers = {
    Accept                 = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2026-03-10"
  }
}

resource "restapi_object" "automerge_policy" {
  for_each = {
    for repo in var.repos : repo.name => repo
    if !contains(repo.topics, "no-automerge")
  }

  path                    = "/repos/${var.GITHUB_OWNER}/${each.key}/actions/policies"
  ignore_server_additions = true
  data = jsonencode({
    name        = "Allow pull_request_target for automerge"
    enforcement = "active"
    conditions = {
      workflow_path = {
        include = [".github/workflows/automerge.yml"]
        exclude = []
      }
    }
    rules = [{
      type = "restrict_action_events"
      parameters = {
        allowed_events = [
          "branch_protection_rule",
          "check_run",
          "check_suite",
          "create",
          "delete",
          "deployment",
          "deployment_status",
          "discussion",
          "discussion_comment",
          "fork",
          "gollum",
          "image_version",
          "issue_comment",
          "issues",
          "label",
          "merge_group",
          "milestone",
          "page_build",
          "project",
          "project_card",
          "project_column",
          "public",
          "pull_request",
          "pull_request_review",
          "pull_request_review_comment",
          "pull_request_target",
          "push",
          "registry_package",
          "release",
          "repository_dispatch",
          "schedule",
          "status",
          "watch",
          "workflow_call",
          "workflow_dispatch",
          "workflow_run",
        ]
      }
    }]
  })
}
