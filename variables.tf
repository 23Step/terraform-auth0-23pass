# ---------------------------------------------------------------------------
# Feature Toggles
# ---------------------------------------------------------------------------

variable "enable_oidc_connection" {
  type        = bool
  default     = true
  description = "Provision an Auth0 Enterprise OIDC connection pointing to 23Pass."
}

variable "enable_post_login_action" {
  type        = bool
  default     = true
  description = "Provision a Node 22 Auth0 Post-Login Action enforcing 23Pass assurance tiers, country allowlists, and hardware keys."
}

# ---------------------------------------------------------------------------
# Shared Inputs
# ---------------------------------------------------------------------------

variable "auth0_domain" {
  type        = string
  default     = null
  description = "Optional Auth0 tenant domain (for example, \"acme.au.auth0.com\") used to compute auth0_callback_uri."
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Canonical origin URL of the 23Pass OIDC Provider (no trailing slash)."
}

# ---------------------------------------------------------------------------
# OIDC Connection Inputs (used when enable_oidc_connection = true)
# ---------------------------------------------------------------------------

variable "oidc_connection_name" {
  type        = string
  default     = "23pass"
  description = "Identifier of the Auth0 Enterprise OIDC connection."
}

variable "oidc_display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name shown on Auth0 Universal Login buttons."
}

variable "pass23_client_id" {
  type        = string
  default     = null
  description = "23Pass OIDC Provider client_id (required when enable_oidc_connection = true)."
}

variable "pass23_client_secret" {
  type        = string
  default     = null
  sensitive   = true
  description = "23Pass OIDC Provider client_secret (required when enable_oidc_connection = true)."
}

variable "oidc_scopes" {
  type        = set(string)
  default     = ["openid", "profile", "pass23:assurance"]
  description = "OIDC scopes requested by Auth0 from 23Pass."
}

variable "oidc_connection_type" {
  type        = string
  default     = "back_channel"
  description = "Auth0 OIDC communication channel type: \"back_channel\" (recommended) or \"front_channel\"."
}

variable "oidc_pkce_mode" {
  type        = string
  default     = "S256"
  description = "PKCE mode for the Auth0 OIDC connection (\"S256\", \"auto\", or \"disabled\")."
}

variable "oidc_set_user_root_attributes" {
  type        = string
  default     = "on_each_login"
  description = "When Auth0 syncs root user profile attributes from 23Pass (\"on_each_login\", \"on_first_login\", or \"never_on_login\")."
}

variable "oidc_non_persistent_attrs" {
  type        = set(string)
  default     = []
  description = "Optional set of user attribute names excluded from persistence in Auth0."
}

variable "oidc_attribute_map_mode" {
  type        = string
  default     = "bind_all"
  description = "Auth0 OIDC claim mapping mode: \"bind_all\" (maps all verified 23Pass claims automatically) or \"use_map\"."
}

variable "oidc_attribute_map_attributes" {
  type        = string
  default     = null
  description = "Optional JSON-encoded Auth0 attribute map (used only when oidc_attribute_map_mode = \"use_map\")."
}

variable "oidc_domain_aliases" {
  type        = set(string)
  default     = []
  description = "Optional email domains for Auth0 Home Realm Discovery."
}

variable "oidc_show_as_button" {
  type        = bool
  default     = true
  description = "Display 23Pass as a button on the Auth0 Universal Login screen."
}

variable "oidc_is_domain_connection" {
  type        = bool
  default     = false
  description = "Make the 23Pass connection available to all Auth0 applications in the tenant."
}

variable "oidc_icon_url" {
  type        = string
  default     = null
  description = "Optional HTTPS icon URL for the Auth0 Universal Login button."
}

variable "oidc_enabled_client_ids" {
  type        = set(string)
  default     = []
  description = "Optional set of Auth0 Application client IDs to enable on the 23Pass OIDC connection via auth0_connection_clients."
}

# ---------------------------------------------------------------------------
# Post-Login Action Inputs (used when enable_post_login_action = true)
# ---------------------------------------------------------------------------

variable "action_name" {
  type        = string
  default     = "23Pass Enforce Assurance Claims"
  description = "Name of the Auth0 Post-Login Action."
}

variable "action_runtime" {
  type        = string
  default     = "node22"
  description = "Auth0 Action Node.js runtime (for example, \"node22\")."
}

variable "action_deploy" {
  type        = bool
  default     = true
  description = "Deploy the Auth0 Action immediately so it can be bound to the post-login trigger."
}

variable "action_connection_name" {
  type        = string
  default     = "23pass"
  description = "Auth0 connection name checked by the Post-Login Action when enable_oidc_connection = false."
}

variable "action_enforce_all_connections" {
  type        = bool
  default     = false
  description = "Enforce 23Pass assurance claims across every Auth0 connection instead of only the configured 23Pass connection."
}

variable "action_min_kyc_strength" {
  type        = string
  default     = "standard"
  description = "Minimum required 23Pass kyc_strength tier: \"lite\", \"standard\", or \"strong\"."
}

variable "action_allowed_countries" {
  type        = list(string)
  default     = ["AU"]
  description = "Allowed ISO 3166-1 alpha-2 country codes for verified logins (set to [] to allow any country)."
}

variable "action_require_hardware_key" {
  type        = bool
  default     = false
  description = "Require hardware_key_verified === true (FIDO2 / YubiKey AAL3) to allow login."
}

variable "action_claim_namespace" {
  type        = string
  default     = "https://23pass.com.au/"
  description = "HTTPS namespace prefix for custom ID and Access token claims (must end with \"/\")."
}

variable "action_deny_message_prefix" {
  type        = string
  default     = "23Pass verification policy denied access"
  description = "Prefix included in api.access.deny() messages when a user fails 23Pass assurance enforcement."
}

variable "action_bind_to_post_login_trigger" {
  type        = bool
  default     = false
  description = "Bind the Action directly via auth0_trigger_actions. Defaults to false because auth0_trigger_actions replaces the entire post-login trigger list; compose at root if your tenant already has Post-Login Actions."
}
