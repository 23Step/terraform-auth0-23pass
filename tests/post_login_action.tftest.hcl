mock_provider "auth0" {}

run "post_login_action_safe_defaults" {
  command = apply

  module {
    source = "./modules/post-login-action"
  }

  variables {
    connection_name = "23pass"
  }

  assert {
    condition     = auth0_action.enforce_23pass.runtime == "node22"
    error_message = "Post-Login Action must default to runtime = node22."
  }

  assert {
    condition     = auth0_action.enforce_23pass.deploy == true
    error_message = "Post-Login Action must default to deploy = true."
  }

  assert {
    condition     = length(auth0_trigger_actions.post_login) == 0 && output.trigger_bound == false
    error_message = "bind_to_post_login_trigger must default to false so existing tenant triggers are never overwritten."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const TARGET_CONNECTION = \"23pass\";")
    error_message = "Rendered Action JS must embed TARGET_CONNECTION."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const MIN_KYC_STRENGTH = \"standard\";")
    error_message = "Rendered Action JS must embed default MIN_KYC_STRENGTH = standard."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const ALLOWED_COUNTRIES = [\"AU\"];")
    error_message = "Rendered Action JS must embed default ALLOWED_COUNTRIES = [\"AU\"]."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const CLAIM_NAMESPACE = \"https://23pass.com.au/\";")
    error_message = "Rendered Action JS must embed default CLAIM_NAMESPACE."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "exports.onExecutePostLogin = async (event, api) =>")
    error_message = "Rendered Action JS must export onExecutePostLogin handler."
  }
}

run "post_login_action_opt_in_trigger_and_strong_hwk" {
  command = apply

  module {
    source = "./modules/post-login-action"
  }

  variables {
    connection_name            = "23pass-prod"
    min_kyc_strength           = "strong"
    allowed_countries          = ["au", "nz"]
    require_hardware_key       = true
    claim_namespace            = "https://security.acme.com.au/"
    bind_to_post_login_trigger = true
  }

  assert {
    condition     = length(auth0_trigger_actions.post_login) == 1 && output.trigger_bound == true
    error_message = "Opt-in bind_to_post_login_trigger = true must create auth0_trigger_actions."
  }

  assert {
    condition     = auth0_trigger_actions.post_login[0].trigger == "post-login"
    error_message = "auth0_trigger_actions must target the post-login trigger."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const TARGET_CONNECTION = \"23pass-prod\";")
    error_message = "Rendered Action JS must embed custom TARGET_CONNECTION."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const MIN_KYC_STRENGTH = \"strong\";")
    error_message = "Rendered Action JS must embed MIN_KYC_STRENGTH = strong."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const ALLOWED_COUNTRIES = [\"AU\",\"NZ\"];")
    error_message = "Rendered Action JS must normalize country codes to uppercase."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const REQUIRE_HARDWARE_KEY = true;")
    error_message = "Rendered Action JS must enable REQUIRE_HARDWARE_KEY."
  }

  assert {
    condition     = strcontains(auth0_action.enforce_23pass.code, "const CLAIM_NAMESPACE = \"https://security.acme.com.au/\";")
    error_message = "Rendered Action JS must embed custom CLAIM_NAMESPACE."
  }
}

run "post_login_action_rejects_invalid_min_kyc_strength" {
  command = plan

  module {
    source = "./modules/post-login-action"
  }

  variables {
    min_kyc_strength = "platinum"
  }

  expect_failures = [
    var.min_kyc_strength,
  ]
}

run "post_login_action_rejects_invalid_claim_namespace" {
  command = plan

  module {
    source = "./modules/post-login-action"
  }

  variables {
    claim_namespace = "https://23pass.com.au"
  }

  expect_failures = [
    var.claim_namespace,
  ]
}
