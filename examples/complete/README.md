# Complete Example — Auth0 Enterprise OIDC + Post-Login Assurance Action

Deploys the complete Auth0 + 23Pass baseline in a single Terraform configuration:

1. **23Pass Enterprise OIDC Connection** (`back_channel`, PKCE `S256`, `openid profile pass23:assurance` scopes, optional Auth0 application binding)
2. **Node 22 Post-Login Action** enforcing `kyc_strength >= standard` and `country == "AU"`, attaching custom namespaced claims under `https://23pass.com.au/`
3. **Explicit Root `auth0_trigger_actions`** composition so additional Post-Login Actions can be added safely without overwriting existing triggers

## Usage

Authenticate via `AUTH0_CLIENT_ID` / `AUTH0_CLIENT_SECRET` (or `AUTH0_API_TOKEN`), then run:

```bash
terraform init
terraform plan \
  -var="auth0_domain=acme.au.auth0.com" \
  -var="pass23_client_id=<23PASS_CLIENT_ID>" \
  -var="pass23_client_secret=<23PASS_CLIENT_SECRET>"
```
