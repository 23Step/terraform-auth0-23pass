# Changelog

All notable changes to `terraform-auth0-23pass` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-26

### Added

- Root module composing `oidc-connection` and `post-login-action` behind `enable_oidc_connection` and `enable_post_login_action` feature toggles.
- `modules/oidc-connection`: Provisions an Auth0 Enterprise OIDC connection (`auth0_connection` with `strategy = "oidc"`, `type = "back_channel"`, PKCE `S256`, discovery against `https://auth.23pass.com/.well-known/openid-configuration`, `openid profile pass23:assurance` scopes, and optional `auth0_connection_clients` application binding).
- `modules/post-login-action`: Provisions a Node 22 Auth0 Post-Login Action (`auth0_action`, `post-login` v3) enforcing `min_kyc_strength` (`lite` < `standard` < `strong`), `allowed_countries`, and optional `require_hardware_key` (`hardware_key_verified === true`), while copying verified claims to custom namespaced ID and Access token claims, with opt-in `auth0_trigger_actions` binding (`bind_to_post_login_trigger = false` by default).
- Standalone runnable examples under `examples/complete`, `examples/oidc-connection-only`, and `examples/post-login-action-only`.
- GitHub Actions CI running `terraform fmt -check`, `terraform validate`, `tflint`, and OpenTofu validation.
