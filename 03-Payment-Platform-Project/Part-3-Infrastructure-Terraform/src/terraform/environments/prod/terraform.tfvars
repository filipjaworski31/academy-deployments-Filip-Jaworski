# Project Configuration
resource_group_name = "rg-finpay-prod"
location            = "westeurope"
environment         = "prod"

# Networking
vnet_name                     = "vnet-finpay-prod"
vnet_address_space            = "10.0.0.0/16"
gateway_subnet_cidr           = "10.0.2.0/24"
aks_subnet_cidr               = "10.0.0.0/23"
private_endpoints_subnet_cidr = "10.0.3.0/24"

# Container Registry
acr_name = "finpayacrfilip"
acr_sku  = "Basic"

# Key Vault
keyvault_name = "kv-finpay-prod-59k321"

# PostgreSQL Configuration (OLD - for reference)
postgresql_name      = "finpay-postgres-prod"
postgres_admin_login = "psqladmin"

# VM Database Configuration (Part 4)
# Changed to D2s_v3: 2 vCPU, 8GB RAM (more reliable availability)
vm_database_size         = "Standard_D2s_v3"
vm_admin_username        = "azureuser"
vm_database_disk_size_gb = 32

# Tags
tags = {
  Project     = "FinPay"
  ManagedBy   = "Terraform"
  Environment = "Production"
  Part        = "4-Migration"
  Student     = "Filip-Jaworski"
}
