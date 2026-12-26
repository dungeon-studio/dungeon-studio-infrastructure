# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT

locals {
  github_owner = "dungeon-studio"

  dungeon_studio_zone_id = local.bootstrap.cloudflare_zone_id

  # The environment where CI waits for approval of Terraform changes. It holds
  # no secrets, so any ref can use it.
  terraform_plan_approval = {
    reviewers         = ["alunduil"]
    can_admins_bypass = false
  }
}
