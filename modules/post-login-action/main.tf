locals {
  normalized_allowed_countries = [for c in var.allowed_countries : upper(trimspace(c))]

  action_code = templatefile("${path.module}/templates/enforce-23pass-claims.js.tftpl", {
    connection_name         = var.connection_name
    enforce_all_connections = var.enforce_all_connections
    min_kyc_strength        = var.min_kyc_strength
    allowed_countries       = local.normalized_allowed_countries
    require_hardware_key    = var.require_hardware_key
    claim_namespace         = var.claim_namespace
    deny_message_prefix     = var.deny_message_prefix
  })
}

resource "auth0_action" "enforce_23pass" {
  name    = var.action_name
  runtime = var.runtime
  deploy  = var.deploy
  code    = local.action_code

  supported_triggers {
    id      = "post-login"
    version = "v3"
  }
}

# IMPORTANT: auth0_trigger_actions is authoritative for the entire post-login trigger list.
# Leave bind_to_post_login_trigger = false (default) if your Auth0 tenant already runs
# other post-login Actions, and compose auth0_trigger_actions at your root stack instead.
resource "auth0_trigger_actions" "post_login" {
  count = var.bind_to_post_login_trigger ? 1 : 0

  trigger = "post-login"

  actions {
    id           = auth0_action.enforce_23pass.id
    display_name = auth0_action.enforce_23pass.name
  }
}
