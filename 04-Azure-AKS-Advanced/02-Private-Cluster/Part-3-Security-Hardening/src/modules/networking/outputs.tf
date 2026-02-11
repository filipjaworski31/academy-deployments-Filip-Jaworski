output "resource_group_name" {
  value       = azurerm_resource_group.main.name
  description = "Name of the resource group"
}

output "vnet_id" {
  value       = azurerm_virtual_network.main.id
  description = "ID of the virtual network"
}

output "vnet_name" {
  value       = azurerm_virtual_network.main.name
  description = "Name of the virtual network"
}

output "subnet_system_id" {
  value       = azurerm_subnet.system.id
  description = "ID of the system subnet"
}

output "subnet_workload_id" {
  value       = azurerm_subnet.workload.id
  description = "ID of the workload subnet"
}

output "subnet_bastion_id" {
  value       = azurerm_subnet.bastion.id
  description = "ID of the bastion VM subnet"
}

output "subnet_azure_bastion_id" {
  value       = azurerm_subnet.azure_bastion.id
  description = "ID of the Azure Bastion subnet"
}

output "nat_gateway_id" {
  value       = azurerm_nat_gateway.main.id
  description = "ID of the NAT Gateway"
}

output "route_table_id" {
  value       = azurerm_route_table.aks.id
  description = "ID of the route table"
}
