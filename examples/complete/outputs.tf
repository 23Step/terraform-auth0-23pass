output "oidc_connection" {
  description = "Register auth0_callback_uri on your 23Pass OIDC client."
  value       = module.pass23_auth0.oidc_connection
}

output "post_login_action" {
  description = "Created Auth0 Post-Login Action ID and deployed version."
  value       = module.pass23_auth0.post_login_action
}
