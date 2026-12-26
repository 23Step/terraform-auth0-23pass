# OIDC Connection Only Example

Minimal example provisioning only the **23Pass Enterprise OIDC Connection** (`modules/oidc-connection`) and attaching it to an Auth0 Application.

## Usage

```bash
terraform init
terraform plan \
  -var="auth0_domain=acme.au.auth0.com" \
  -var="pass23_client_id=<23PASS_CLIENT_ID>" \
  -var="pass23_client_secret=<23PASS_CLIENT_SECRET>" \
  -var="auth0_app_client_id=<AUTH0_APP_CLIENT_ID>"
```
