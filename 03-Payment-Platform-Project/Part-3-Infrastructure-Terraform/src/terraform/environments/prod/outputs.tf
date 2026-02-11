# Networking Outputs
output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = module.networking.vnet_id
}

output "aks_subnet_id" {
  description = "ID of AKS subnet"
  value       = module.networking.aks_subnet_id
}

output "private_endpoints_subnet_id" {
  description = "ID of private endpoints subnet"
  value       = module.networking.private_endpoints_subnet_id
}

# ACR Outputs
output "acr_id" {
  description = "ID of Azure Container Registry"
  value       = module.acr.acr_id
}

output "acr_login_server" {
  description = "Login server for ACR"
  value       = module.acr.acr_login_server
}

# Key Vault Outputs
output "keyvault_id" {
  description = "ID of Key Vault"
  value       = module.keyvault.keyvault_id
}

output "keyvault_uri" {
  description = "URI of Key Vault"
  value       = module.keyvault.keyvault_uri
}

# VM Database Outputs (Part 4)
output "vm_database_id" {
  description = "ID of PostgreSQL VM"
  value       = module.vm_database.vm_id
}

output "vm_database_private_ip" {
  description = "Private IP address of PostgreSQL VM"
  value       = module.vm_database.private_ip_address
}

output "vm_database_connection_string" {
  description = "PostgreSQL connection string"
  value       = module.vm_database.connection_string
  sensitive   = true
}

output "vm_database_ssh_command" {
  description = "SSH command to connect to database VM"
  value       = module.vm_database.ssh_command
}

# PostgreSQL Outputs (OLD - commented for Part 4)
# output "postgresql_fqdn" {
#   description = "FQDN of PostgreSQL Flexible Server"
#   value       = module.postgresql.postgresql_fqdn
# }
#
# output "postgresql_database_name" {
#   description = "Name of the PostgreSQL database"
#   value       = module.postgresql.database_name
# }

# Log Analytics Outputs
output "log_analytics_workspace_id" {
  description = "ID of Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "log_analytics_workspace_key" {
  description = "Primary shared key of Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.main.primary_shared_key
  sensitive   = true
}
