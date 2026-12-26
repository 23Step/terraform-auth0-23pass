output "connection_id" {
  description = "Auth0 resource ID of the created 23Pass Enterprise OIDC connection."
  value       = auth0_connection.pass23.id
}

output "connection_name" {
  description = "Name of the Auth0 Enterprise OIDC connection (pass this to modules/post-login-action)."
  value       = auth0_connection.pass23.name
}

output "auth0_callback_uri" {
  description = "Auth0 callback URI to register as an allowed Redirect URI on your 23Pass OIDC client (null if auth0_domain was not supplied)."
  value       = local.auth0_callback_uri
}

output "pass23_setup_summary" {
  description = "Summary of the configured 23Pass OIDC connection values for registration and verification."
  value = {
    connection_id      = auth0_connection.pass23.id
    connection_name    = auth0_connection.pass23.name
    discovery_url      = local.discovery_url
    auth0_callback_uri = local.auth0_callback_uri
    pass23_client_id   = var.pass23_client_id
    connection_type    = var.connection_type
    pkce_mode          = var.pkce_mode
    scopes             = sort(tolist(var.oidc_scopes))
    attribute_map_mode = var.attribute_map_mode
    enabled_client_ids = sort(tolist(var.enabled_client_ids))
  }
}
