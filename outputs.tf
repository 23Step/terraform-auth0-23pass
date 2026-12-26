output "oidc_connection" {
  description = "Outputs from the oidc-connection submodule (null when enable_oidc_connection = false)."
  value = var.enable_oidc_connection ? {
    connection_id        = module.oidc_connection[0].connection_id
    connection_name      = module.oidc_connection[0].connection_name
    auth0_callback_uri   = module.oidc_connection[0].auth0_callback_uri
    pass23_setup_summary = module.oidc_connection[0].pass23_setup_summary
  } : null
}

output "post_login_action" {
  description = "Outputs from the post-login-action submodule (null when enable_post_login_action = false)."
  value = var.enable_post_login_action ? {
    action_id         = module.post_login_action[0].action_id
    action_name       = module.post_login_action[0].action_name
    action_version_id = module.post_login_action[0].action_version_id
    trigger_bound     = module.post_login_action[0].trigger_bound
  } : null
}
