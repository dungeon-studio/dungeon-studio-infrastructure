# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT

locals {
  infrastructure_repository = "dungeon-studio-infrastructure"
}

module "dungeon_studio_infrastructure" {
  source = "../modules/github_repository"

  name        = local.infrastructure_repository
  description = "Organization infrastructure as code for Dungeon Studio, managed with Terraform."
  topics      = ["approval-drill"]

  # A Renovate merge applies the infrastructure layer, so these checks are the
  # only gate on that apply.
  required_status_checks = {
    contexts = [
      # Runs only when a dependency update changes resources. GitHub reports
      # a skipped job as passed, so other pull requests can still merge.
      "Approve Terraform changes in dependency updates",
      "Plan Terraform infrastructure layer",
      "Run pre-commit hooks",
      "Validate Terraform",
    ]
    # The apply plans again after merge. A pull request behind develop was
    # planned without develop's newer commits, so the apply can differ from
    # the plan it showed.
    strict = true
  }
  releases                  = false
  require_code_owner_review = true
  renovate_automerge        = true

  # The approval job in pull-request.yml waits for a reviewer here. Any ref can
  # use this environment because it holds no secrets.
  environments = {
    terraform-plan-changes = {
      reviewers         = ["alunduil"]
      can_admins_bypass = false
    }
  }

  org_allowed_action_patterns = local.org_allowed_action_patterns
}

import {
  to = module.dungeon_studio_infrastructure.github_repository.this
  id = local.infrastructure_repository
}

import {
  to = module.dungeon_studio_infrastructure.github_branch_default.this
  id = local.infrastructure_repository
}

import {
  to = module.dungeon_studio_infrastructure.github_repository_dependabot_security_updates.this
  id = local.infrastructure_repository
}

import {
  to = module.dungeon_studio_infrastructure.github_workflow_repository_permissions.this
  id = local.infrastructure_repository
}

import {
  to = module.dungeon_studio_infrastructure.github_actions_repository_permissions.this
  id = local.infrastructure_repository
}

# None of these is secret. Actions masks secrets in workflow logs, which would
# hide these values while debugging a failed federation.
resource "github_actions_variable" "gcp_deployer" {
  for_each = {
    GCP_WORKLOAD_IDENTITY_PROVIDER = local.bootstrap.workload_identity_provider
    GCP_DEPLOYER_RO_EMAIL          = local.bootstrap.github_deployer_ro_email
    GCP_DEPLOYER_RW_EMAIL          = local.bootstrap.github_deployer_rw_email
  }

  repository    = local.infrastructure_repository
  variable_name = each.key
  value         = each.value
}
