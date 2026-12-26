# Auth0 Post-Login Action — 23Pass Assurance & Hardware-Key Enforcement

Provisions a **Node 22 Auth0 Post-Login Action** (`auth0_action`, `post-login` v3) that:

1. Matches logins arriving from your configured 23Pass OIDC connection (or all connections when `enforce_all_connections = true`).
2. Enforces `min_kyc_strength` (`lite` < `standard` < `strong`), optional `allowed_countries` (default `["AU"]`), and optional `require_hardware_key` (`hardware_key_verified === true`) via fail-closed `api.access.deny(...)`.
3. Copies verified 23Pass claims (`kyc_strength`, `kyc_lane`, `country`, `hardware_key_verified`, `verified_factors`) into custom namespaced ID and Access token claims (`claim_namespace`, default `https://23pass.com.au/`).

## Why `bind_to_post_login_trigger` Defaults to `false`

Auth0's `auth0_trigger_actions` resource is **authoritative for the entire `post-login` trigger pipeline**. If your Auth0 tenant already runs other Post-Login Actions, setting `bind_to_post_login_trigger = true` would detach them.

- **Fresh Auth0 tenants**: Set `bind_to_post_login_trigger = true` to bind automatically.
- **Existing Auth0 tenants**: Keep `bind_to_post_login_trigger = false` and compose `module.post_login_action.action_id` into your existing root `auth0_trigger_actions` resource:

```hcl
resource "auth0_trigger_actions" "post_login" {
  trigger = "post-login"

  actions {
    id           = auth0_action.existing_enrichment.id
    display_name = auth0_action.existing_enrichment.name
  }

  actions {
    id           = module.post_login_action.action_id
    display_name = module.post_login_action.action_name
  }
}
```

## Usage

```hcl
module "post_login_action" {
  source  = "23Step/23pass/auth0//modules/post-login-action"
  version = "~> 1.0"

  connection_name      = "23pass"
  min_kyc_strength     = "standard"
  allowed_countries    = ["AU"]
  require_hardware_key = false
  claim_namespace      = "https://23pass.com.au/"
}
```
