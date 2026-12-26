# Terraform & OpenTofu Module: Auth0 for 23Pass, 23Verify & 23Vault

[![CI](https://github.com/23Step/terraform-auth0-23pass/actions/workflows/ci.yml/badge.svg)](https://github.com/23Step/terraform-auth0-23pass/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official **Terraform** and **OpenTofu** module for integrating **Auth0** with the **23Step** identity & trust suite — **23Pass**, **23Verify**, and **23Vault**.

> **Scope — 3FA Login & CIAM Enforcement:** This module integrates **23Pass** as an upstream **Enterprise OIDC Identity Provider** inside your Auth0 tenant (`auth0/auth0` `v1.x`) and enforces verified Australian identity assurance tiers (`kyc_strength`), country allowlists, and FIDO2 hardware keys inside a **Node 22 Post-Login Action** before issuing application tokens. For Route Guard / edge protection modules, see the [Companion 23Step Terraform Modules](#companion-23step-terraform-modules) table below.

## Submodules

| Module | Registry Source | What It Provisions |
| --- | --- | --- |
| **Root (all-in-one)** | `23Step/23pass/auth0` | Composes `oidc-connection` and `post-login-action` behind `enable_oidc_connection` and `enable_post_login_action` toggles |
| **OIDC Connection (3FA Login)** | `23Step/23pass/auth0//modules/oidc-connection` | Auth0 Enterprise OIDC connection (`strategy = "oidc"`, `type = "back_channel"`, PKCE `S256`, discovery against `https://auth.23pass.com/.well-known/openid-configuration`, `openid profile pass23:assurance` scopes) + optional `auth0_connection_clients` application binding |
| **Post-Login Enforcement Action** | `23Step/23pass/auth0//modules/post-login-action` | Node 22 Auth0 `post-login` v3 Action enforcing `min_kyc_strength`, `allowed_countries`, and optional FIDO2 `require_hardware_key`, copying verified claims into namespaced ID/Access tokens, with opt-in `auth0_trigger_actions` binding |

## Quick Start

### 1. Auth0 Enterprise OIDC Connection (23Pass 3FA Login)

```hcl
module "oidc_connection" {
  source  = "23Step/23pass/auth0//modules/oidc-connection"
  version = "~> 1.0"

  auth0_domain         = "acme.au.auth0.com"
  pass23_client_id     = var.pass23_client_id
  pass23_client_secret = var.pass23_client_secret
  enabled_client_ids   = [var.auth0_app_client_id]
}
```

After applying, register `module.oidc_connection.auth0_callback_uri` (`https://<your-tenant>/login/callback`) as an allowed Redirect URI on your **23Pass OIDC 3FA Provider** client in the 23Pass Dashboard.

### 2. Node 22 Post-Login Assurance Enforcement Action

```hcl
module "post_login_action" {
  source  = "23Step/23pass/auth0//modules/post-login-action"
  version = "~> 1.0"

  connection_name            = module.oidc_connection.connection_name
  min_kyc_strength           = "standard"
  allowed_countries          = ["AU"]
  require_hardware_key       = false
  claim_namespace            = "https://23pass.com.au/"
  bind_to_post_login_trigger = false
}

resource "auth0_trigger_actions" "post_login" {
  trigger = "post-login"

  actions {
    id           = module.post_login_action.action_id
    display_name = module.post_login_action.action_name
  }
}
```

> **Why `bind_to_post_login_trigger` defaults to `false`:** Auth0's `auth0_trigger_actions` resource manages the **entire** `post-login` trigger list. Keeping it `false` prevents accidentally detaching existing Actions on established tenants; compose `auth0_trigger_actions` at your root module or set `bind_to_post_login_trigger = true` on fresh Auth0 tenants.

## Enforced 23Pass Assurance Claims (`modules/post-login-action`)

| Namespaced Token Claim | Example Value | Purpose |
| --- | --- | --- |
| `<namespace>kyc_strength` | `"lite"`, `"standard"`, `"strong"` | Verified 23Pass assurance tier (`lite` < `standard` < `strong`) |
| `<namespace>kyc_lane` | `"au_id_biometric"`, `"au_strong_3fa"` | Verification lane completed during 23Pass authentication |
| `<namespace>country` | `"AU"` | Verified ISO 3166-1 alpha-2 country code |
| `<namespace>hardware_key_verified` | `true` / `false` | Whether a phishing-resistant FIDO2 / YubiKey (AAL3) factor was verified |
| `<namespace>verified_factors` | `["passkey", "au_id", "hardware_key"]` | Verified authentication & identity factors emitted by 23Pass |

## Security Highlights

- **Back-Channel OIDC + PKCE `S256`**: Tokens are exchanged server-to-server using `type = "back_channel"` and `connection_settings.pkce = "S256"`.
- **Fail-Closed Policy Enforcement**: Missing or insufficient `kyc_strength`, disallowed countries, or missing FIDO2 hardware keys are immediately blocked via `api.access.deny(...)`.
- **Safe Trigger Management**: Opt-in `auth0_trigger_actions` binding avoids overwriting pre-existing tenant Actions.
- **Zero PII Stored in Auth0**: Only pairwise `sub` and assurance claims flow into Auth0 — no driver licence images, passport numbers, or raw identity documents are stored.

## Requirements

| Name | Version |
| --- | --- |
| `terraform` / `tofu` | `>= 1.6.0` |
| `auth0/auth0` | `>= 1.0.0, < 2.0.0` |

## Examples

- [`examples/complete`](examples/complete) — Complete Auth0 Enterprise OIDC connection + Node 22 Post-Login Action + explicit root trigger binding
- [`examples/oidc-connection-only`](examples/oidc-connection-only) — Minimal 23Pass Enterprise OIDC connection attached to an Auth0 application
- [`examples/post-login-action-only`](examples/post-login-action-only) — High-assurance Strong 3FA + FIDO2 Hardware Key Post-Login Action only

## Testing & CI Security

- **Unit & contract tests (`tests/*.tftest.hcl`)**: Run `terraform test` or `tofu test` locally with zero credentials using inline `mock_provider "auth0" {}` blocks verifying OIDC back-channel + PKCE `S256`, `pass23:assurance` scope, `node22` Action rendering, safe `bind_to_post_login_trigger = false` default, and negative validation checks.
- **Node 22 Post-Login Action runtime E2E (`tests/e2e-action/`)**: Run `node --test tests/e2e-action/test-post-login-action.mjs` (executed automatically on every PR in `.github/workflows/ci.yml`) to execute `onExecutePostLogin(event, api)` across `standard`/`strong`, country allowlist, and FIDO2 hardware key enforcement scenarios.
- **Fork isolation & live sandbox E2E**: `.github/workflows/ci.yml` is 100% zero-secret and fork-safe (`permissions: { contents: read }`, `persist-credentials: false`, SHA-pinned Actions, never `pull_request_target`). Maintainer-only live Auth0 sandbox testing lives in `.github/workflows/e2e-live.yml` (`workflow_dispatch` only, `main`-only, protected `e2e-sandbox` Environment, `bind_to_post_login_trigger = false`, drift check, and guaranteed `if: always()` destroy).

## Companion 23Step Terraform Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 9 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 9 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream external OIDC 3FA IdP |

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
