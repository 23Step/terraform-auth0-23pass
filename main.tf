module "oidc_connection" {
  source = "./modules/oidc-connection"
  count  = var.enable_oidc_connection ? 1 : 0

  connection_name          = var.oidc_connection_name
  display_name             = var.oidc_display_name
  auth0_domain             = var.auth0_domain
  pass23_auth_origin       = var.pass23_auth_origin
  pass23_client_id         = var.pass23_client_id
  pass23_client_secret     = var.pass23_client_secret
  oidc_scopes              = var.oidc_scopes
  connection_type          = var.oidc_connection_type
  pkce_mode                = var.oidc_pkce_mode
  set_user_root_attributes = var.oidc_set_user_root_attributes
  non_persistent_attrs     = var.oidc_non_persistent_attrs
  attribute_map_mode       = var.oidc_attribute_map_mode
  attribute_map_attributes = var.oidc_attribute_map_attributes
  domain_aliases           = var.oidc_domain_aliases
  show_as_button           = var.oidc_show_as_button
  is_domain_connection     = var.oidc_is_domain_connection
  icon_url                 = var.oidc_icon_url
  enabled_client_ids       = var.oidc_enabled_client_ids
}

module "post_login_action" {
  source = "./modules/post-login-action"
  count  = var.enable_post_login_action ? 1 : 0

  action_name                = var.action_name
  runtime                    = var.action_runtime
  deploy                     = var.action_deploy
  connection_name            = var.enable_oidc_connection ? module.oidc_connection[0].connection_name : var.action_connection_name
  enforce_all_connections    = var.action_enforce_all_connections
  min_kyc_strength           = var.action_min_kyc_strength
  allowed_countries          = var.action_allowed_countries
  require_hardware_key       = var.action_require_hardware_key
  claim_namespace            = var.action_claim_namespace
  deny_message_prefix        = var.action_deny_message_prefix
  bind_to_post_login_trigger = var.action_bind_to_post_login_trigger
}
