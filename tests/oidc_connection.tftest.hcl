mock_provider "auth0" {}

run "oidc_connection_defaults" {
  command = apply

  module {
    source = "./modules/oidc-connection"
  }

  variables {
    auth0_domain         = "acme.au.auth0.com"
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
  }

  assert {
    condition     = auth0_connection.pass23.strategy == "oidc"
    error_message = "Auth0 connection strategy must be oidc."
  }

  assert {
    condition     = auth0_connection.pass23.options[0].type == "back_channel"
    error_message = "Auth0 OIDC connection must default to back_channel."
  }

  assert {
    condition     = auth0_connection.pass23.options[0].connection_settings[0].pkce == "S256"
    error_message = "Auth0 OIDC connection must enforce PKCE S256."
  }

  assert {
    condition     = auth0_connection.pass23.options[0].discovery_url == "https://auth.23pass.com/.well-known/openid-configuration"
    error_message = "Auth0 OIDC connection must point to https://auth.23pass.com/.well-known/openid-configuration."
  }

  assert {
    condition     = contains(auth0_connection.pass23.options[0].scopes, "openid") && contains(auth0_connection.pass23.options[0].scopes, "pass23:assurance")
    error_message = "Auth0 OIDC connection must request openid and pass23:assurance scopes."
  }

  assert {
    condition     = output.auth0_callback_uri == "https://acme.au.auth0.com/login/callback"
    error_message = "Expected auth0_callback_uri to equal https://acme.au.auth0.com/login/callback."
  }

  assert {
    condition     = length(auth0_connection_clients.pass23) == 0
    error_message = "Expected zero auth0_connection_clients resources when enabled_client_ids is empty."
  }
}

run "oidc_connection_with_enabled_clients" {
  command = apply

  module {
    source = "./modules/oidc-connection"
  }

  variables {
    auth0_domain         = "acme.au.auth0.com"
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
    enabled_client_ids   = ["app-client-1", "app-client-2"]
  }

  assert {
    condition     = length(auth0_connection_clients.pass23) == 1
    error_message = "Expected auth0_connection_clients to be created when enabled_client_ids is non-empty."
  }

  assert {
    condition     = auth0_connection_clients.pass23[0].enabled_clients == toset(["app-client-1", "app-client-2"])
    error_message = "Expected auth0_connection_clients.enabled_clients to match provided client IDs."
  }
}

run "oidc_connection_rejects_missing_openid_scope" {
  command = plan

  module {
    source = "./modules/oidc-connection"
  }

  variables {
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
    oidc_scopes          = ["profile", "pass23:assurance"]
  }

  expect_failures = [
    var.oidc_scopes,
  ]
}
