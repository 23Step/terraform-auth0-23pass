module "pass23_auth0_e2e" {
  source = "../.."

  enable_oidc_connection            = var.enable_oidc_connection
  enable_post_login_action          = var.enable_post_login_action
  auth0_domain                      = var.auth0_domain
  oidc_connection_name              = "e2e-${var.run_id}"
  oidc_display_name                 = "23Pass E2E ${var.run_id}"
  pass23_client_id                  = "e2e-client-${var.run_id}"
  pass23_client_secret              = var.e2e_client_secret
  action_name                       = "23Pass E2E Action ${var.run_id}"
  action_connection_name            = "e2e-${var.run_id}"
  action_min_kyc_strength           = "standard"
  action_allowed_countries          = ["AU"]
  action_require_hardware_key       = false
  action_bind_to_post_login_trigger = false
}
