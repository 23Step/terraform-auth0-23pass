# Auth0 Enterprise OIDC Connection — 23Pass Verified 3FA

Provisions an **Auth0 Enterprise OIDC Connection** (`auth0_connection` with `strategy = "oidc"`) backed by **23Pass** (`https://auth.23pass.com/.well-known/openid-configuration`), using **Back-Channel Authorization Code + PKCE (`S256`)** and `bind_all` claim mapping so verified assurance claims (`kyc_strength`, `kyc_lane`, `country`, `hardware_key_verified`, `verified_factors`) flow directly into Auth0 Actions.

## Security Highlights

- **Back-Channel + PKCE S256**: Tokens are exchanged server-to-server using `type = "back_channel"` and `pkce = "S256"`.
- **Automatic Assurance Claim Mapping**: Uses `attribute_map.mapping_mode = "bind_all"` and `scopes = ["openid", "profile", "pass23:assurance"]` so `modules/post-login-action` can enforce `kyc_strength`, country, and FIDO2 hardware keys without storing government ID documents in Auth0.
- **Scoped Application Binding**: Optionally attaches the connection to specific Auth0 applications via `auth0_connection_clients` (`enabled_client_ids`).

## Usage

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

Register `module.oidc_connection.auth0_callback_uri` (`https://<your-tenant>/login/callback`) as an allowed Redirect URI on your 23Pass OIDC client in the 23Pass Dashboard.
