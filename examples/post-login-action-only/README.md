# Post-Login Action Only Example

Provisions only the **23Pass Post-Login Assurance Enforcement Action** (`modules/post-login-action`) configured for high-assurance **Strong 3FA + FIDO2 Hardware Key (AAL3)** enforcement in Australia (`country == "AU"`).

## Usage

```bash
terraform init
terraform plan \
  -var="auth0_domain=acme.au.auth0.com" \
  -var="connection_name=23pass"
```
