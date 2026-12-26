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

variable "connection_name" {
  type        = string
  default     = "23pass"
  description = "Existing Auth0 Enterprise OIDC connection name for 23Pass."
}

module "post_login_action" {
  source = "../../modules/post-login-action"

  connection_name            = var.connection_name
  min_kyc_strength           = "strong"
  allowed_countries          = ["AU"]
  require_hardware_key       = true
  claim_namespace            = "https://23pass.com.au/"
  bind_to_post_login_trigger = false
}

output "action_id" {
  description = "Action ID to attach in your root auth0_trigger_actions resource."
  value       = module.post_login_action.action_id
}

output "action_version_id" {
  description = "Deployed Action version ID."
  value       = module.post_login_action.action_version_id
}
