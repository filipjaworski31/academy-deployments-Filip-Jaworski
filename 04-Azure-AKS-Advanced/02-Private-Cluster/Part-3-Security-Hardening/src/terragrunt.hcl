locals {
  common_tags = {
    project     = "aks-private-cluster"
    environment = "dev"
    managed_by  = "terragrunt"
  }
}

remote_state {
  backend = "azurerm"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    resource_group_name  = "rg-tfstate-aks-private"
    storage_account_name = "tfstateaksprivfilip"
    container_name       = "tfstate"
    key                  = "${path_relative_to_include()}/terraform.tfstate"
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<PROVIDER
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      # Wymuszamy nową wersję, która obsługuje poprawne API Azure
      version = "3.116.0"
    }
  }
}
provider "azurerm" {
  skip_provider_registration = true
  use_oidc                   = true
  features {}
}
PROVIDER
}

terraform {
  extra_arguments "retry_lock" {
    commands  = [
      "init",
      "apply",
      "refresh",
      "import",
      "plan",
      "taint",
      "untaint"
    ]
    arguments = [
      "-lock-timeout=20m"
    ]
  }
}
