terraform {
  required_version = ">= 1.5.0"

  required_providers {
    cibcloud = {
      source  = "registry.cib.echonet/cibcloud/cibcloud"
      version = ">= 2.0.0"
    }
  }

  backend "remote" {}
}
