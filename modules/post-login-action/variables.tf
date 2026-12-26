variable "action_name" {
  type        = string
  default     = "23Pass Enforce Assurance Claims"
  description = "Name of the Auth0 Post-Login Action."

  validation {
    condition     = length(trimspace(var.action_name)) > 0
    error_message = "action_name must not be empty."
  }
}

variable "runtime" {
  type        = string
  default     = "node22"
  description = "Auth0 Actions Node.js runtime version (\"node18\", \"node22\", or \"node26\")."

  validation {
    condition     = contains(["node18", "node22", "node26"], var.runtime)
    error_message = "runtime must be one of \"node18\", \"node22\", or \"node26\"."
  }
}

variable "deploy" {
  type        = bool
  default     = true
  description = "Deploy the Auth0 Action immediately so it can be attached to the post-login trigger."
}

variable "connection_name" {
  type        = string
  default     = "23pass"
  description = "Auth0 connection name that triggers 23Pass claim enforcement (ignored when enforce_all_connections = true)."

  validation {
    condition     = length(trimspace(var.connection_name)) > 0
    error_message = "connection_name must not be empty."
  }
}

variable "enforce_all_connections" {
  type        = bool
  default     = false
  description = "When true, enforces 23Pass assurance claims on every Auth0 login regardless of connection name."
}

variable "min_kyc_strength" {
  type        = string
  default     = "standard"
  description = "Minimum required 23Pass kyc_strength tier (ordered: \"lite\" < \"standard\" < \"strong\")."

  validation {
    condition     = contains(["lite", "standard", "strong"], var.min_kyc_strength)
    error_message = "min_kyc_strength must be \"lite\", \"standard\", or \"strong\"."
  }
}

variable "allowed_countries" {
  type        = list(string)
  default     = ["AU"]
  description = "Optional ISO 3166-1 alpha-2 country allowlist (defaults to [\"AU\"]). Set to [] to allow any verified country."

  validation {
    condition     = alltrue([for c in var.allowed_countries : can(regex("^[A-Za-z]{2}$", trimspace(c)))])
    error_message = "Every entry in allowed_countries must be a 2-letter ISO 3166-1 alpha-2 country code (for example, \"AU\" or \"NZ\")."
  }
}

variable "require_hardware_key" {
  type        = bool
  default     = false
  description = "When true, denies logins unless hardware_key_verified === true (or \"hardware_key\" is present in verified_factors)."
}

variable "claim_namespace" {
  type        = string
  default     = "https://23pass.com.au/"
  description = "HTTPS namespace URI prefix for custom ID and Access token claims (must end with \"/\")."

  validation {
    condition     = can(regex("^https://[a-zA-Z0-9.-]+(/[^\\s]*)?/$", var.claim_namespace))
    error_message = "claim_namespace must be a valid HTTPS URI ending with a trailing slash (for example, https://23pass.com.au/)."
  }
}

variable "deny_message_prefix" {
  type        = string
  default     = "23Pass verification policy denied access"
  description = "Prefix used in api.access.deny() reason messages."
}

variable "bind_to_post_login_trigger" {
  type        = bool
  default     = false
  description = "Bind the Action to the Auth0 post-login trigger via auth0_trigger_actions. Defaults to false because auth0_trigger_actions manages the entire trigger list and would detach existing post-login Actions on busy tenants."
}
