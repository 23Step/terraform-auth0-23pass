variable "connection_name" {
  type        = string
  default     = "23pass"
  description = "Auth0 Enterprise OIDC connection identifier (letters, numbers, and hyphens; 1 to 35 characters)."

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,34}$", var.connection_name))
    error_message = "connection_name must start with an alphanumeric character and contain only letters, numbers, and hyphens (1 to 35 characters)."
  }
}

variable "display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name shown on Auth0 Universal Login buttons."
}

variable "auth0_domain" {
  type        = string
  default     = null
  description = "Optional Auth0 tenant domain (for example, \"acme.au.auth0.com\") used to compute auth0_callback_uri."

  validation {
    condition     = var.auth0_domain == null || can(regex("^[a-zA-Z0-9][a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.auth0_domain))
    error_message = "auth0_domain must be a bare hostname without protocol or trailing slash (for example, acme.au.auth0.com)."
  }
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Canonical HTTPS origin URL of the 23Pass OIDC Provider (without a trailing slash)."

  validation {
    condition     = can(regex("^https://[^/]+$", var.pass23_auth_origin))
    error_message = "pass23_auth_origin must be an HTTPS origin without a trailing slash (for example, https://auth.23pass.com)."
  }
}

variable "pass23_client_id" {
  type        = string
  nullable    = false
  description = "23Pass OIDC Provider client_id (created in 23Pass Dashboard -> OIDC 3FA Provider -> Auth0)."

  validation {
    condition     = length(trimspace(var.pass23_client_id)) > 0
    error_message = "pass23_client_id must not be empty."
  }
}

variable "pass23_client_secret" {
  type        = string
  nullable    = false
  sensitive   = true
  description = "23Pass OIDC Provider client_secret used by Auth0 back-channel token exchange."

  validation {
    condition     = length(trimspace(var.pass23_client_secret)) > 0
    error_message = "pass23_client_secret must not be empty."
  }
}

variable "oidc_scopes" {
  type        = set(string)
  default     = ["openid", "profile", "pass23:assurance"]
  description = "OIDC scopes requested from 23Pass. Must include \"openid\" (include \"pass23:assurance\" to receive kyc_strength, kyc_lane, country, hardware_key_verified, and verified_factors)."

  validation {
    condition     = contains(var.oidc_scopes, "openid")
    error_message = "oidc_scopes must include \"openid\"."
  }
}

variable "connection_type" {
  type        = string
  default     = "back_channel"
  description = "Auth0 OIDC communication channel type: \"back_channel\" (Authorization Code + PKCE, recommended) or \"front_channel\"."

  validation {
    condition     = contains(["back_channel", "front_channel"], var.connection_type)
    error_message = "connection_type must be either \"back_channel\" or \"front_channel\"."
  }
}

variable "pkce_mode" {
  type        = string
  default     = "S256"
  description = "PKCE mode for the Auth0 Enterprise OIDC connection: \"S256\" (recommended), \"auto\", or \"disabled\"."

  validation {
    condition     = contains(["auto", "S256", "disabled"], var.pkce_mode)
    error_message = "pkce_mode must be \"S256\", \"auto\", or \"disabled\"."
  }
}

variable "set_user_root_attributes" {
  type        = string
  default     = "on_each_login"
  description = "Controls when Auth0 updates root user profile attributes from 23Pass: \"on_each_login\", \"on_first_login\", or \"never_on_login\"."

  validation {
    condition     = contains(["on_each_login", "on_first_login", "never_on_login"], var.set_user_root_attributes)
    error_message = "set_user_root_attributes must be \"on_each_login\", \"on_first_login\", or \"never_on_login\"."
  }
}

variable "non_persistent_attrs" {
  type        = set(string)
  default     = []
  description = "Optional set of user attribute names that Auth0 should not persist in its user store."
}

variable "attribute_map_mode" {
  type        = string
  default     = "bind_all"
  description = "Auth0 OIDC attribute mapping mode: \"bind_all\" (automatically forwards 23Pass assurance claims to event.user) or \"use_map\"."

  validation {
    condition     = contains(["bind_all", "use_map"], var.attribute_map_mode)
    error_message = "attribute_map_mode must be either \"bind_all\" or \"use_map\"."
  }
}

variable "attribute_map_attributes" {
  type        = string
  default     = null
  description = "Optional JSON-encoded Auth0 attribute map (only used when attribute_map_mode = \"use_map\")."
}

variable "domain_aliases" {
  type        = set(string)
  default     = []
  description = "Optional email domains for Auth0 Home Realm Discovery (for example, [\"acme.com.au\"])."
}

variable "show_as_button" {
  type        = bool
  default     = true
  description = "Display this 23Pass connection as a button on the Auth0 Universal Login page."
}

variable "is_domain_connection" {
  type        = bool
  default     = false
  description = "Enable this connection for all applications in the Auth0 tenant (domain-level connection)."
}

variable "icon_url" {
  type        = string
  default     = null
  description = "Optional HTTPS icon URL shown on the Auth0 Universal Login button."

  validation {
    condition     = var.icon_url == null || can(regex("^https://", var.icon_url))
    error_message = "icon_url must be a valid HTTPS URL when specified."
  }
}

variable "enabled_client_ids" {
  type        = set(string)
  default     = []
  description = "Optional set of Auth0 Application client IDs to enable on this 23Pass connection using auth0_connection_clients."
}
