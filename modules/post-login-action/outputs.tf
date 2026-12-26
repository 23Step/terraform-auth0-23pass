output "action_id" {
  description = "Auth0 Action ID (pass this into your root auth0_trigger_actions block when composing multiple post-login Actions)."
  value       = auth0_action.enforce_23pass.id
}

output "action_name" {
  description = "Display name of the Auth0 Post-Login Action."
  value       = auth0_action.enforce_23pass.name
}

output "action_version_id" {
  description = "Deployed version ID of the Auth0 Post-Login Action."
  value       = auth0_action.enforce_23pass.version_id
}

output "trigger_bound" {
  description = "Whether this module bound the Action to the post-login trigger via auth0_trigger_actions."
  value       = var.bind_to_post_login_trigger
}
