# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT

locals {
  github_owner = "dungeon-studio"

  dungeon_studio_zone_id = local.bootstrap.cloudflare_zone_id

  # Settings for the environment where a repository's CI waits for approval of
  # Terraform changes. Any ref can use it because it holds no secrets.
  terraform_plan_approval = {
    reviewers         = ["alunduil"]
    can_admins_bypass = false
  }
}
