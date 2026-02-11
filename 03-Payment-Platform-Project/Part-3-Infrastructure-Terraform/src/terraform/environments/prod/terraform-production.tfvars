# PRODUCTION CONFIGURATION
# Real-world scenario: D4 tier for payment platform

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

# PostgreSQL (OLD)
postgresql_name      = "finpay-postgres-prod"
postgres_admin_login = "psqladmin"

# VM Database - PRODUCTION CONFIGURATION
# Matches D4ds_v4 managed PostgreSQL capability
# Cost: ~$160/month vs $338 managed = $178/month savings
vm_database_size         = "Standard_D4s_v3"     # 4 vCPU, 16GB RAM
vm_admin_username        = "azureuser"
vm_database_disk_size_gb = 128                   # Production data size
vm_database_disk_type    = "Premium_LRS"         # Premium SSD for performance

# Tags
tags = {
  Project        = "FinPay"
  ManagedBy      = "Terraform"
  Environment    = "Production"
  Part           = "4-Migration"
  Tier           = "Production"
  Note           = "Real-world production configuration"
}
