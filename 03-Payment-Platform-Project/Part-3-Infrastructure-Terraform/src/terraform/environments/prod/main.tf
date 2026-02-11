terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.71.0"
    }
  }
}

provider "azurerm" {
  skip_provider_registration = true
  
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
}

# Data source for current client configuration
data "azurerm_client_config" "current" {}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = var.tags
}

# Networking Module
module "networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  vnet_name           = var.vnet_name
  vnet_address_space  = var.vnet_address_space

  gateway_subnet_cidr           = var.gateway_subnet_cidr
  aks_subnet_cidr               = var.aks_subnet_cidr
  private_endpoints_subnet_cidr = var.private_endpoints_subnet_cidr

  tags = var.tags
}

# Azure Container Registry Module
module "acr" {
  source = "../../modules/acr"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  acr_name            = var.acr_name
  sku                 = var.acr_sku

  tags = var.tags
}

# Temporary managed identity for Key Vault access
resource "azurerm_user_assigned_identity" "keyvault_access" {
  name                = "id-keyvault-access-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  tags = var.tags
}

# Key Vault Module
module "keyvault" {
  source = "../../modules/keyvault"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  keyvault_name       = var.keyvault_name

  vnet_id                = module.networking.vnet_id
  subnet_id              = module.networking.private_endpoints_subnet_id
  aks_identity_object_id = azurerm_user_assigned_identity.keyvault_access.principal_id

  tags = var.tags
}

# RBAC Role Assignment: Key Vault Secrets Officer for current user
resource "azurerm_role_assignment" "keyvault_secrets_officer" {
  scope                = module.keyvault.keyvault_id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id

  # Wait for Key Vault creation
  depends_on = [
    module.keyvault
  ]
}

# Store PostgreSQL password in Key Vault
resource "azurerm_key_vault_secret" "postgres_password" {
  name         = "postgres-vm-password"
  value        = var.postgres_admin_password
  key_vault_id = module.keyvault.keyvault_id

  depends_on = [
    azurerm_role_assignment.keyvault_secrets_officer
  ]
}

# VM Database Module (NEW - Part 4)
module "vm_database" {
  source = "../../modules/vm-database"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  environment         = var.environment

  subnet_id         = module.networking.private_endpoints_subnet_id
  allowed_subnet_id = module.networking.aks_subnet_id

  vm_size                 = var.vm_database_size
  admin_username          = var.vm_admin_username
  admin_ssh_key           = var.vm_admin_ssh_key
  postgres_admin_password = var.postgres_admin_password
  disk_size_gb            = var.vm_database_disk_size_gb

  tags = var.tags
}

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-finpay-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.tags
}
