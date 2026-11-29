# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT

module "genshin_dungeon_studio" {
  source = "../modules/github_repository"

  name        = "genshin.dungeon.studio"
  description = "Genshin Impact team builder — manage your character and weapon collection, build team compositions, and plan your roster."

  required_status_checks = {
    contexts = [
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

# Rulesets made by hand before the module managed genshin's rules, declared as
# GitHub holds them so their import changes nothing.
#
# The provider can't express this ruleset's code_quality rule or its pull
# request rule's require_extra_approval_for_unattributed_changes
# (integrations/terraform-provider-github#3664). It ignores both on read, so
# they plan no diff, but any update to this resource would drop them.
resource "github_repository_ruleset" "genshin_protect_develop" {
  name        = "Protect develop branch"
  repository  = "genshin.dungeon.studio"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion                = true
    non_fast_forward        = true
    required_linear_history = true

    pull_request {
      allowed_merge_methods             = ["merge", "squash", "rebase"]
      dismiss_stale_reviews_on_push     = true
      require_code_owner_review         = true
      require_last_push_approval        = false
      required_approving_review_count   = 0
      required_review_thread_resolution = false
    }

    required_code_scanning {
      required_code_scanning_tool {
        tool                      = "CodeQL"
        alerts_threshold          = "errors"
        security_alerts_threshold = "high_or_higher"
      }
    }
  }
}

import {
  to = github_repository_ruleset.genshin_protect_develop
  id = "genshin.dungeon.studio:12159725"
}

resource "github_repository_ruleset" "genshin_copilot_review" {
  name        = "Code Quality Copilot review for default branch"
  repository  = "genshin.dungeon.studio"
  target      = "branch"
  enforcement = "disabled"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    copilot_code_review {
      review_on_push             = true
      review_draft_pull_requests = true
    }
  }
}

import {
  to = github_repository_ruleset.genshin_copilot_review
  id = "genshin.dungeon.studio:19465920"
}
