locals {
  discovery_url      = "${var.pass23_auth_origin}/.well-known/openid-configuration"
  auth0_callback_uri = var.auth0_domain != null ? "https://${var.auth0_domain}/login/callback" : null
  userinfo_scope     = join(" ", sort(tolist(var.oidc_scopes)))
}

resource "auth0_connection" "pass23" {
  name                 = var.connection_name
  display_name         = var.display_name
  strategy             = "oidc"
  show_as_button       = var.show_as_button
  is_domain_connection = var.is_domain_connection

  options {
    type                     = var.connection_type
    discovery_url            = local.discovery_url
    client_id                = var.pass23_client_id
    client_secret            = var.pass23_client_secret
    scopes                   = var.oidc_scopes
    set_user_root_attributes = var.set_user_root_attributes
    non_persistent_attrs     = length(var.non_persistent_attrs) > 0 ? var.non_persistent_attrs : null
    domain_aliases           = length(var.domain_aliases) > 0 ? var.domain_aliases : null
    icon_url                 = var.icon_url

    connection_settings {
      pkce = var.pkce_mode
    }

    attribute_map {
      mapping_mode   = var.attribute_map_mode
      userinfo_scope = local.userinfo_scope
      attributes     = var.attribute_map_mode == "use_map" ? var.attribute_map_attributes : null
    }
  }
}

resource "auth0_connection_clients" "pass23" {
  count = length(var.enabled_client_ids) > 0 ? 1 : 0

  connection_id   = auth0_connection.pass23.id
  enabled_clients = var.enabled_client_ids
}
