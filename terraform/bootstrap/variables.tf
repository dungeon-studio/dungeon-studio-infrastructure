# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT

variable "billing_account_id" {
  type        = string
  description = "Billing account to attach to the project. Lives in bootstrap so the deployer service accounts never need billing permissions."

  validation {
    condition     = can(regex("^[0-9A-Z]{6}-[0-9A-Z]{6}-[0-9A-Z]{6}$", var.billing_account_id))
    error_message = "Billing account ID must be 18 characters: XXXXXX-XXXXXX-XXXXXX (6 alphanumeric, hyphen, 6 alphanumeric, hyphen, 6 alphanumeric)"
  }
}

variable "grafana_cloud_access_policy_token" {
  type        = string
  sensitive   = true
  description = <<-EOT
    Grafana Cloud access policy token for this run. Delete it afterwards.

    1. Open https://dungeonstudio.grafana.net/a/grafana-auth-app
    2. On dungeon-studio-infrastructure-bootstrap, choose Add token.
    3. Set a one-day expiry and copy the token.
  EOT
}

variable "cloudflare_bootstrap_token" {
  type        = string
  sensitive   = true
  description = <<-EOT
    Bootstrap Cloudflare token, rolled by hand for each run.
    Export it as TF_VAR_cloudflare_bootstrap_token: a token pasted at this
    prompt can arrive corrupted.

    At https://dash.cloudflare.com/profile/api-tokens edit
    dungeon-studio-bootstrap, set Token expiration to start today and end
    tomorrow, then roll it.

    If it does not exist, choose Create token there, under My Profile: the
    account's Account API tokens page makes tokens that cannot mint other
    tokens. Name it dungeon-studio-bootstrap, set the same expiration, and
    grant:

    Account policy, Include | dungeon-studio:

      Account & Billing | API Tokens              | Edit
      Email & Messaging | Email Routing Addresses | Edit

    Add new policy, a zone policy over all zones from dungeon-studio:

      DNS & Zones | Zone | Edit
      DNS & Zones | DNS  | Edit

    Full steps: docs/how-to/create-cloudflare-bootstrap-token.md
  EOT
}
