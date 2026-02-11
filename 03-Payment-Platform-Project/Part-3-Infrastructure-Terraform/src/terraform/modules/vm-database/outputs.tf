output "vm_id" {
  description = "ID of the PostgreSQL VM"
  value       = azurerm_linux_virtual_machine.postgres_vm.id
}

output "vm_name" {
  description = "Name of the PostgreSQL VM"
  value       = azurerm_linux_virtual_machine.postgres_vm.name
}

output "private_ip_address" {
  description = "Private IP address of PostgreSQL VM"
  value       = azurerm_network_interface.postgres_vm.private_ip_address
}

output "connection_string" {
  description = "PostgreSQL connection string for applications"
  value       = "postgresql://finpay_app:${var.postgres_admin_password}@${azurerm_network_interface.postgres_vm.private_ip_address}:5432/finpay_db"
  sensitive   = true
}

output "admin_username" {
  description = "VM administrator username"
  value       = var.admin_username
}

output "ssh_command" {
  description = "SSH command to connect to VM"
  value       = "ssh ${var.admin_username}@${azurerm_network_interface.postgres_vm.private_ip_address}"
}
