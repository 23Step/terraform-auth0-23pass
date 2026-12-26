module "pass23_auth0" {
  source = "../.."

  auth0_domain = var.auth0_domain

  # 1. 23Pass Enterprise OIDC Connection (Back-Channel + PKCE S256)
  enable_oidc_connection  = true
  oidc_connection_name    = "23pass"
  oidc_display_name       = "23Pass Verified 3FA"
  pass23_client_id        = var.pass23_client_id
  pass23_client_secret    = var.pass23_client_secret
  oidc_enabled_client_ids = var.auth0_app_client_ids

  # 2. Node 22 Post-Login Action enforcing kyc_strength >= standard, AU country, and namespaced claims
  enable_post_login_action          = true
  action_min_kyc_strength           = "standard"
  action_allowed_countries          = ["AU"]
  action_require_hardware_key       = false
  action_claim_namespace            = "https://23pass.com.au/"
  action_bind_to_post_login_trigger = false
}

# Compose the post-login trigger explicitly at root so existing Actions are preserved.
resource "auth0_trigger_actions" "post_login" {
  trigger = "post-login"

  actions {
    id           = module.pass23_auth0.post_login_action.action_id
    display_name = module.pass23_auth0.post_login_action.action_name
  }
}
