terraform {
  required_version = ">= 1.6.0"

  required_providers {
    auth0 = {
      source  = "auth0/auth0"
      version = ">= 1.0.0, < 2.0.0"
    }
  }
}

provider "auth0" {
  domain = var.auth0_domain
}

variable "auth0_domain" {
  type        = string
  description = "Auth0 tenant domain (for example, acme.au.auth0.com)."
}

variable "pass23_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id."
}

variable "pass23_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}

variable "auth0_app_client_id" {
  type        = string
  description = "Auth0 Application client ID to enable on the 23Pass OIDC connection."
}

module "oidc_connection" {
  source = "../../modules/oidc-connection"

  auth0_domain         = var.auth0_domain
  pass23_client_id     = var.pass23_client_id
  pass23_client_secret = var.pass23_client_secret
  enabled_client_ids   = [var.auth0_app_client_id]
}

output "pass23_setup_summary" {
  description = "Register auth0_callback_uri in your 23Pass Dashboard OIDC client."
  value       = module.oidc_connection.pass23_setup_summary
}
