# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `terraform-auth0-23pass`, please report it privately rather than opening a public GitHub issue:

- **Email**: security@23step.com
- **Security Advisory**: Use GitHub's private vulnerability reporting on `23Step/terraform-auth0-23pass`

Please include reproduction steps, affected module path/version, and potential impact. We aim to acknowledge reports within 2 business days.

## Security Design Principles

- **Back-channel OIDC with PKCE S256**: `modules/oidc-connection` defaults to `type = "back_channel"` and `pkce = "S256"`, verifying RS256 ID tokens via `https://auth.23pass.com/.well-known/openid-configuration`.
- **Fail-closed Post-Login enforcement**: `modules/post-login-action` denies sign-ins (`api.access.deny`) whenever `kyc_strength`, `country`, or `hardware_key_verified` claims are missing or below the configured policy threshold.
- **Safe trigger composition**: `bind_to_post_login_trigger` defaults to `false` so applying the module never silently overwrites existing Auth0 `post-login` Actions on an active tenant.
- **Sensitive secret handling**: `pass23_client_secret` is marked `sensitive = true` across root and submodules; store Terraform state in an encrypted backend (such as S3 + KMS, GCS + CMEK, or HCP Terraform) and never commit `.tfvars` files.
- **Zero PII retention**: 23Pass emits pairwise `sub` identifiers and assurance claims (`kyc_strength`, `kyc_lane`, `country`, `hardware_key_verified`, `verified_factors`) without exposing Australian driver licences, passports, or identity documents; configure `non_persistent_attrs` if additional Auth0 profile suppression is required.

## Testing & CI Security

- **Fork-safe zero-secret CI (`.github/workflows/ci.yml`)**: Runs exclusively on `push` (`main` and `v*` tags) and `pull_request` (never `pull_request_target`) with `permissions: { contents: read }`, `persist-credentials: false`, and zero Auth0 credentials. Executes `terraform fmt`, `terraform validate`, `tflint`, `terraform test`, `tofu test`, and a zero-dependency Node 22 runtime E2E suite (`e2e-post-login-action`) executing the rendered Post-Login Action across policy permutations.
- **Maintainer-only live sandbox E2E (`.github/workflows/e2e-live.yml`)**: Triggered strictly via `workflow_dispatch` (choice inputs only), gated by `github.repository_owner == '23Step' && github.ref == 'refs/heads/main'` and the protected `e2e-sandbox` GitHub Environment, with zero `${{ ... }}` interpolation inside `run:` blocks. Provisions ephemeral `e2e-<run_id>` resources with `action_bind_to_post_login_trigger = false`, verifies zero drift, and always runs `terraform destroy` in an `if: always()` step.
- **Supply-chain hardening**: Every GitHub Action across `.github/workflows/` is pinned to an immutable full-length commit SHA rather than floating tags, with explicit `timeout-minutes` and `concurrency` controls.
