output "vm_id" {
  value       = azurerm_linux_virtual_machine.bastion.id
  description = "ID of the bastion VM"
}

output "vm_name" {
  value       = azurerm_linux_virtual_machine.bastion.name
  description = "Name of the bastion VM"
}

output "vm_private_ip" {
  value       = azurerm_network_interface.bastion.private_ip_address
  description = "Private IP of the bastion VM"
}

output "bastion_host_id" {
  value       = azurerm_bastion_host.main.id
  description = "ID of the Azure Bastion host"
}