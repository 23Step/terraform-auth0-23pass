#!/usr/bin/env node
/**
 * Zero-dependency Node 22 runtime E2E tests for the Auth0 Post-Login Action template:
 * modules/post-login-action/templates/enforce-23pass-claims.js.tftpl
 */

import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const TEMPLATE_PATH = path.resolve(
  __dirname,
  "../../modules/post-login-action/templates/enforce-23pass-claims.js.tftpl"
);
const RAW_TEMPLATE = fs.readFileSync(TEMPLATE_PATH, "utf8");

/**
 * Emulates Terraform's templatefile() for enforce-23pass-claims.js.tftpl:
 * substitutes ${jsonencode(<var>)} placeholders and unescapes $$ -> $.
 */
function renderAction(overrides = {}) {
  const vars = {
    connection_name: "23pass",
    enforce_all_connections: false,
    min_kyc_strength: "standard",
    allowed_countries: ["AU"],
    require_hardware_key: false,
    claim_namespace: "https://23pass.com.au/",
    deny_message_prefix: "23Pass verification policy denied access",
    ...overrides,
  };

  // Normalize country codes the same way modules/post-login-action/main.tf does
  vars.allowed_countries = vars.allowed_countries.map((c) => c.trim().toUpperCase());

  // Replace Terraform template interpolations and unescape $$ in a single pass
  const rendered = RAW_TEMPLATE.replace(/\$\$|\$\{jsonencode\(([a-z_]+)\)\}/g, (match, varName) => {
    if (match === "$$") {
      return "$";
    }
    assert.ok(Object.hasOwn(vars, varName), `Unexpected template variable: ${varName}`);
    return JSON.stringify(vars[varName]);
  });

  // Verify no unresolved Terraform template interpolations remain
  assert.ok(
    !rendered.includes("${jsonencode("),
    "Rendered Action JS still contains unresolved ${jsonencode(...)} expressions"
  );

  const moduleObj = { exports: {} };
  const wrapper = vm.runInThisContext(
    `(function(exports, module) {\n"use strict";\n${rendered}\n})`,
    { filename: "enforce-23pass-claims.js" }
  );
  wrapper(moduleObj.exports, moduleObj);

  assert.equal(
    typeof moduleObj.exports.onExecutePostLogin,
    "function",
    "Rendered Action must export onExecutePostLogin"
  );
  return {
    code: rendered,
    onExecutePostLogin: moduleObj.exports.onExecutePostLogin,
  };
}

function createMockApi() {
  const denials = [];
  const idTokenClaims = {};
  const accessTokenClaims = {};

  return {
    denials,
    idTokenClaims,
    accessTokenClaims,
    api: {
      access: {
        deny(reason) {
          denials.push(reason);
        },
      },
      idToken: {
        setCustomClaim(name, value) {
          idTokenClaims[name] = value;
        },
      },
      accessToken: {
        setCustomClaim(name, value) {
          accessTokenClaims[name] = value;
        },
      },
    },
  };
}

test("Config 1 (standard + AU): non-23Pass connections pass through untouched", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "standard",
    allowed_countries: ["AU"],
    require_hardware_key: false,
  });

  const mock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "Username-Password-Authentication" },
      user: { email: "staff@acme.com.au" },
    },
    mock.api
  );

  assert.deepEqual(mock.denials, []);
  assert.deepEqual(mock.idTokenClaims, {});
  assert.deepEqual(mock.accessTokenClaims, {});
});

test("Config 1 (standard + AU): lite kyc_strength is denied", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "standard",
    allowed_countries: ["AU"],
  });

  const mock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "23pass" },
      user: { kyc_strength: "lite", country: "AU", hardware_key_verified: false },
    },
    mock.api
  );

  assert.equal(mock.denials.length, 1);
  assert.match(mock.denials[0], /required kyc_strength "standard", received "lite"/);
  assert.deepEqual(mock.idTokenClaims, {});
  assert.deepEqual(mock.accessTokenClaims, {});
});

test("Config 1 (standard + AU): standard + AU user is allowed and claims are attached", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "standard",
    allowed_countries: ["AU"],
  });

  const mock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "23pass" },
      user: {
        kyc_strength: "standard",
        kyc_lane: "au_id_biometric",
        country: "AU",
        hardware_key_verified: false,
        verified_factors: ["passkey", "au_id"],
      },
    },
    mock.api
  );

  assert.deepEqual(mock.denials, []);
  const expected = {
    "https://23pass.com.au/kyc_strength": "standard",
    "https://23pass.com.au/kyc_lane": "au_id_biometric",
    "https://23pass.com.au/country": "AU",
    "https://23pass.com.au/hardware_key_verified": false,
    "https://23pass.com.au/verified_factors": ["passkey", "au_id"],
  };
  assert.deepEqual(mock.idTokenClaims, expected);
  assert.deepEqual(mock.accessTokenClaims, expected);
});

test("Config 1 (standard + AU): non-AU country is denied when allowed_countries = ['AU']", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "standard",
    allowed_countries: ["AU"],
  });

  const mock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "23pass" },
      user: { kyc_strength: "strong", country: "US", hardware_key_verified: true },
    },
    mock.api
  );

  assert.equal(mock.denials.length, 1);
  assert.match(mock.denials[0], /verified country "US" is not permitted/);
  assert.deepEqual(mock.idTokenClaims, {});
});

test("Config 2 (strong + AU + require_hardware_key): lite and standard tiers are denied", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "strong",
    allowed_countries: ["AU"],
    require_hardware_key: true,
    claim_namespace: "https://security.acme.com.au/",
  });

  for (const strength of ["lite", "standard"]) {
    const mock = createMockApi();
    await onExecutePostLogin(
      {
        connection: { name: "23pass" },
        user: { kyc_strength: strength, country: "AU", hardware_key_verified: true },
      },
      mock.api
    );
    assert.equal(mock.denials.length, 1, `Expected ${strength} to be denied`);
    assert.match(mock.denials[0], new RegExp(`required kyc_strength "strong", received "${strength}"`));
  }
});

test("Config 2 (strong + AU + require_hardware_key): synced passkey (hardware_key_verified: false) is denied", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "strong",
    allowed_countries: ["AU"],
    require_hardware_key: true,
    claim_namespace: "https://security.acme.com.au/",
  });

  const mock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "23pass" },
      user: {
        kyc_strength: "strong",
        kyc_lane: "au_strong_3fa",
        country: "AU",
        hardware_key_verified: false,
        verified_factors: ["passkey", "au_id"],
      },
    },
    mock.api
  );

  assert.equal(mock.denials.length, 1);
  assert.match(mock.denials[0], /verified FIDO2 hardware security key is required/);
  assert.deepEqual(mock.idTokenClaims, {});
  assert.deepEqual(mock.accessTokenClaims, {});
});

test("Config 2 (strong + AU + require_hardware_key): verified Strong + AU + FIDO2 HWK user is allowed with all namespaced claims", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "strong",
    allowed_countries: ["AU"],
    require_hardware_key: true,
    claim_namespace: "https://security.acme.com.au/",
  });

  const mock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "23pass" },
      user: {
        kyc_strength: "strong",
        kyc_lane: "au_strong_3fa",
        country: "au",
        hardware_key_verified: true,
        verified_factors: ["passkey", "au_id", "hardware_key"],
      },
    },
    mock.api
  );

  assert.deepEqual(mock.denials, []);
  const expected = {
    "https://security.acme.com.au/kyc_strength": "strong",
    "https://security.acme.com.au/kyc_lane": "au_strong_3fa",
    "https://security.acme.com.au/country": "AU",
    "https://security.acme.com.au/hardware_key_verified": true,
    "https://security.acme.com.au/verified_factors": ["passkey", "au_id", "hardware_key"],
  };
  assert.deepEqual(mock.idTokenClaims, expected);
  assert.deepEqual(mock.accessTokenClaims, expected);
});

test("Config 2 (strong + AU + require_hardware_key): app_metadata fallback and string verified_factors containing hardware_key succeed", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "strong",
    allowed_countries: ["AU"],
    require_hardware_key: true,
  });

  const mock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "23pass" },
      user: {
        app_metadata: {
          kyc_strength: "strong",
          country: "AU",
          verified_factors: "passkey, au_id, hardware_key",
        },
      },
    },
    mock.api
  );

  assert.deepEqual(mock.denials, []);
  assert.equal(mock.idTokenClaims["https://23pass.com.au/hardware_key_verified"], true);
  assert.deepEqual(mock.accessTokenClaims["https://23pass.com.au/verified_factors"], [
    "passkey",
    "au_id",
    "hardware_key",
  ]);
});

test("Config 3 (multi-country ['AU', 'NZ'] + enforce_all_connections): allows AU and NZ, denies GB across all connections", async () => {
  const { onExecutePostLogin } = renderAction({
    min_kyc_strength: "standard",
    allowed_countries: ["AU", "NZ"],
    require_hardware_key: false,
    enforce_all_connections: true,
  });

  for (const country of ["AU", "NZ"]) {
    const mock = createMockApi();
    await onExecutePostLogin(
      {
        connection: { name: "custom-enterprise-oidc" },
        user: { kyc_strength: "standard", country, verified_factors: ["passkey"] },
      },
      mock.api
    );
    assert.deepEqual(mock.denials, [], `Expected country ${country} to be allowed`);
    assert.equal(mock.idTokenClaims["https://23pass.com.au/country"], country);
    assert.equal(mock.accessTokenClaims["https://23pass.com.au/country"], country);
  }

  const deniedMock = createMockApi();
  await onExecutePostLogin(
    {
      connection: { name: "custom-enterprise-oidc" },
      user: { kyc_strength: "strong", country: "GB", hardware_key_verified: true },
    },
    deniedMock.api
  );
  assert.equal(deniedMock.denials.length, 1);
  assert.match(deniedMock.denials[0], /verified country "GB" is not permitted/);
});
