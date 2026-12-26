mock_provider "auth0" {}

run "root_disabled_defaults" {
  command = apply

  variables {
    enable_oidc_connection   = false
    enable_post_login_action = false
  }

  assert {
    condition     = output.oidc_connection == null
    error_message = "Expected oidc_connection output to be null when enable_oidc_connection = false."
  }

  assert {
    condition     = output.post_login_action == null
    error_message = "Expected post_login_action output to be null when enable_post_login_action = false."
  }
}

run "root_combined_oidc_and_post_login_action" {
  command = apply

  variables {
    enable_oidc_connection            = true
    enable_post_login_action          = true
    auth0_domain                      = "acme.au.auth0.com"
    pass23_client_id                  = "pass23-client-test"
    pass23_client_secret              = "pass23-secret-test"
    oidc_enabled_client_ids           = ["auth0-app-client-1"]
    action_min_kyc_strength           = "standard"
    action_allowed_countries          = ["AU"]
    action_bind_to_post_login_trigger = false
  }

  assert {
    condition     = output.oidc_connection != null
    error_message = "Expected oidc_connection output to be populated when enable_oidc_connection = true."
  }

  assert {
    condition     = output.oidc_connection.connection_name == "23pass"
    error_message = "Expected default Auth0 OIDC connection name to be 23pass."
  }

  assert {
    condition     = output.oidc_connection.auth0_callback_uri == "https://acme.au.auth0.com/login/callback"
    error_message = "Expected exact Auth0 callback URI."
  }

  assert {
    condition     = output.oidc_connection.pass23_setup_summary.discovery_url == "https://auth.23pass.com/.well-known/openid-configuration"
    error_message = "Expected discovery URL pointing to https://auth.23pass.com/.well-known/openid-configuration."
  }

  assert {
    condition     = output.post_login_action != null
    error_message = "Expected post_login_action output to be populated when enable_post_login_action = true."
  }

  assert {
    condition     = output.post_login_action.trigger_bound == false
    error_message = "Expected safe default bind_to_post_login_trigger = false."
  }
}
