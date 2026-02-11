output "server_id" {
  value       = azurerm_postgresql_flexible_server.postgres.id
  description = "PostgreSQL server ID"
}

output "server_name" {
  value       = azurerm_postgresql_flexible_server.postgres.name
  description = "PostgreSQL server name"
}

output "server_fqdn" {
  value       = azurerm_postgresql_flexible_server.postgres.fqdn
  description = "PostgreSQL server FQDN"
}

output "database_name" {
  value       = azurerm_postgresql_flexible_server_database.main.name
  description = "Database name"
}