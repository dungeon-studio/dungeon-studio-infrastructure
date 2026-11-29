<!-- SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# Create the Cloudflare bootstrap token

`terraform/bootstrap/` uses this token to create and sign the `dungeon.studio`
zone, add the destination `privacy@` forwards to, and mint the deployer tokens that
continuous integration authenticates with. It
never enters continuous integration. Cloudflare shows a token's value only when
it creates or rolls the token, so each `just bootstrap` run rolls it for a new
value.

You need Super Administrator on the `dungeon-studio` Cloudflare account.

## Create the token

Create the token once. Later runs roll it instead.

1. At <https://dash.cloudflare.com/profile/api-tokens>, under **My Profile**,
   choose **Create token** and name it `dungeon-studio-bootstrap`. A token
   from the account's **Account API tokens** page cannot mint other tokens.

2. The form opens with an account policy. Set it to `Include`, then
   `dungeon-studio`, and grant:

   | Section           | Permission                | Access |
   | ----------------- | ------------------------- | ------ |
   | Account & Billing | `API Tokens`              | Edit   |
   | Email & Messaging | `Email Routing Addresses` | Edit   |

3. Choose **Add new policy** and add a zone policy. The zone does not exist
   on the first run, so scope it to all zones from the `dungeon-studio`
   account, and grant:

   | Section     | Permission | Access |
   | ----------- | ---------- | ------ |
   | DNS & Zones | `Zone`     | Edit   |
   | DNS & Zones | `DNS`      | Edit   |

4. Set **Token expiration** as in [Run bootstrap](#run-bootstrap), then create
   the token and continue from its step 3.

## Run bootstrap

1. At <https://dash.cloudflare.com/profile/api-tokens>, edit
   `dungeon-studio-bootstrap`. Under **Token expiration** set the start date
   to today and the end date to tomorrow. The token rejects requests before
   its start date and stops working after its end date, so it cannot stand as
   a credential that creates tokens and zones.

2. Roll the token for a new value.

3. Export it, then run bootstrap:

   ```sh
   export TF_VAR_cloudflare_bootstrap_token=...
   just bootstrap
   ```

   Exporting skips Terraform's prompt, which some terminals mangle pastes
   into.

4. Let the token expire. Revoking it deletes the policies the next run rolls.

## Rotate the deployer tokens

Re-running bootstrap keeps the existing deployer tokens. To rotate them,
export a freshly rolled bootstrap token and replace them:

```sh
terraform -chdir=terraform/bootstrap apply \
  -replace='cloudflare_account_token.deployer["ro"]' \
  -replace='cloudflare_account_token.deployer["rw"]'
```

The apply writes the new values to Secret Manager in the same run.
