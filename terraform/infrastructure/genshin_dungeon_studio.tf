# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT

module "genshin_dungeon_studio" {
  source = "../modules/github_repository"

  name        = "genshin.dungeon.studio"
  description = "Genshin Impact team builder — manage your character and weapon collection, build team compositions, and plan your roster."

  required_status_checks = {
    contexts = [
      # Runs only when a dependency update changes resources. GitHub reports
      # a skipped job as passed, so other pull requests can still merge.
      "Approve Terraform changes in dependency updates",
      "Audit workflows",
      "Build and test workspace",
      "Check pull request title",
      "Check schema compatibility",
      "Plan infrastructure",
      "Preview release draft",
      "Preview stale pull request pruning",
      "Run end-to-end tests",
      "Run pre-commit hooks",
      "Scan and smoke-test container",
      "Scan Dockerfile",
      "Scan for verified secrets",
      "Scan Terraform",
      "Smoke-test dev stack",
      "Test against Firestore",
      "Verify toolchain",
    ]
    # Codecov reports patch coverage on every pull request, including ones
    # that change no covered code.
    app_contexts = {
      "codecov/patch" = "codecov"
    }
    code_scanning = {
      CodeQL = {
        alerts_threshold          = "errors"
        security_alerts_threshold = "high_or_higher"
      }
    }
  }
  require_code_owner_review = true
  renovate_automerge        = true
  has_discussions           = true

  org_allowed_action_patterns = local.org_allowed_action_patterns

  # The copilot environment stays undeclared: GitHub manages it for the
  # Copilot coding agent.
  environments = {
    # core holds DNS for every environment. Applying it from release branches
    # too would let each branch revert the other's records.
    core = {
      deployment_branches = ["develop"]
      can_admins_bypass   = false
    }
    dev = {
      deployment_branches = ["develop"]
    }
    staging = {
      deployment_branches = ["release/*"]
    }
    prod = {
      deployment_branches = ["main"]
      reviewers           = ["alunduil"]
    }
    # The approval job in ci.yml waits for a reviewer here. Any ref can use
    # this environment because it holds no secrets.
    terraform-plan-changes = {
      reviewers         = ["alunduil"]
      can_admins_bypass = false
    }
  }

  legacy = {
    squash_only                 = true
    dependabot_security_updates = true
  }
}

moved {
  from = github_repository_ruleset.genshin_develop_ci
  to   = module.genshin_dungeon_studio.github_repository_ruleset.checks["develop"]
}

removed {
  from = github_repository_ruleset.genshin_protect_develop

  lifecycle {
    destroy = true
  }
}

removed {
  from = github_repository_ruleset.genshin_copilot_review

  lifecycle {
    destroy = true
  }
}
