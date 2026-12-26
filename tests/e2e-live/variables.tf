variable "run_id" {
  type        = string
  description = "Unique CI run identifier used to namespace ephemeral Auth0 sandbox resources."
}

variable "auth0_domain" {
  type        = string
  description = "Auth0 sandbox tenant domain (for example, sandbox-23pass.au.auth0.com)."
}

variable "enable_oidc_connection" {
  type        = bool
  default     = true
  description = "Provision an ephemeral 23Pass Enterprise OIDC connection in the sandbox tenant."
}

variable "enable_post_login_action" {
  type        = bool
  default     = true
  description = "Provision an ephemeral Node 22 Post-Login Action (never bound to the post-login trigger)."
}

variable "e2e_client_secret" {
  type        = string
  sensitive   = true
  description = "Ephemeral synthetic client secret generated per CI run for the sandbox OIDC connection."
}
