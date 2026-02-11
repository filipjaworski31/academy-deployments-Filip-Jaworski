# STUDENT CONFIGURATION (Azure Constraints Applied)
# Note: B-series unavailable in West Europe, using D-series minimum

resource_group_name = "rg-finpay-prod"
location            = "westeurope"
environment         = "prod"

# Networking (reuse from Part 3)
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

# PostgreSQL (OLD - for reference)
postgresql_name      = "finpay-postgres-prod"
postgres_admin_login = "psqladmin"

# VM Database - COST-OPTIMIZED D2s_v3
# Note: B1s/B1ms unavailable due to capacity restrictions
# Using D2s_v3 with HDD for minimum D-series cost
vm_database_size         = "Standard_D2s_v3"   # Smallest available: $70/month
vm_admin_username        = "azureuser"
vm_database_disk_size_gb = 32
vm_database_disk_type    = "Standard_LRS"      # HDD instead of SSD: -$2/month

# Tags
tags = {
  Project        = "FinPay"
  ManagedBy      = "Terraform"
  Environment    = "Production"
  Part           = "4-Migration"
  Student        = "Filip-Jaworski"
  Note           = "D2s_v3 due to B-series capacity restrictions"
}
