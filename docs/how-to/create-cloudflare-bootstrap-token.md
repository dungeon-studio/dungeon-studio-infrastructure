<!-- SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# Create the Cloudflare bootstrap token

`terraform/bootstrap/` uses this token to create and sign the `dungeon.studio`
zone, add the address that `privacy@` forwards to, and mint the deployer tokens
that continuous integration authenticates with. It never enters continuous
integration. Cloudflare shows a token's value only when the token is created
or rolled, so each `just bootstrap` run rolls it.

You need Super Administrator on the `dungeon-studio` Cloudflare account.

## Create the token

Do this once.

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

4. Create the token. Discard the value it shows; each run rolls a new one.

## Run bootstrap

1. At <https://dash.cloudflare.com/profile/api-tokens>, edit
   `dungeon-studio-bootstrap`. Under **Token expiration** set the start date
   to today and the end date to tomorrow. The end date keeps a token that
   creates tokens and zones from outliving the run. A later start date leaves
   the token rejected until then.

2. Roll the token and copy the new value.

3. Export it. Exporting skips Terraform's prompt, where some terminals mangle
   pasted tokens.

   ```sh
   export TF_VAR_cloudflare_bootstrap_token=...
   ```

4. Check that the new value is active and carries today's dates. Cloudflare
   does not document whether rolling keeps them.

   ```sh
   curl -s https://api.cloudflare.com/client/v4/user/tokens/verify \
     -H "Authorization: Bearer ${TF_VAR_cloudflare_bootstrap_token}"
   ```

   The result shows `"status": "active"`, with `not_before` today and
   `expires_on` tomorrow. Otherwise, fix the dates and check again.

5. Run bootstrap:

   ```sh
   just bootstrap
   ```

6. Let the token expire. Revoking deletes it, and the next run needs it to
   roll.

## Rotate the deployer tokens

Re-running bootstrap keeps the existing deployer tokens. To rotate them,
export a freshly rolled bootstrap token and replace them:

```sh
terraform -chdir=terraform/bootstrap apply \
  -replace='cloudflare_account_token.deployer["ro"]' \
  -replace='cloudflare_account_token.deployer["rw"]'
```

The apply writes the new values to Secret Manager in the same run.
