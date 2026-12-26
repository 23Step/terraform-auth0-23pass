variable "auth0_domain" {
  type        = string
  description = "Auth0 tenant domain (for example, acme.au.auth0.com)."
}

variable "pass23_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id (Auth0 preset)."
}

variable "pass23_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}

variable "auth0_app_client_ids" {
  type        = set(string)
  default     = []
  description = "Optional set of Auth0 Application client IDs to enable on the 23Pass connection."
}
