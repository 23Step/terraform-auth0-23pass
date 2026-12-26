output "oidc_connection" {
  description = "Ephemeral Auth0 OIDC connection details created during live sandbox E2E."
  value       = module.pass23_auth0_e2e.oidc_connection
}

output "post_login_action" {
  description = "Ephemeral Auth0 Post-Login Action details created during live sandbox E2E."
  value       = module.pass23_auth0_e2e.post_login_action
}
