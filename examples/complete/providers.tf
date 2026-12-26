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
