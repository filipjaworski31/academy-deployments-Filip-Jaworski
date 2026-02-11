variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "server_name" {
  description = "PostgreSQL server name"
  type        = string
}

variable "administrator_login" {
  description = "Admin username"
  type        = string
}

variable "administrator_password" {
  description = "Admin password"
  type        = string
  sensitive   = true
}

variable "sku_name" {
  description = "SKU name"
  type        = string
}

variable "storage_mb" {
  description = "Storage in MB"
  type        = number
}

variable "backup_retention_days" {
  description = "Backup retention days"
  type        = number
}

variable "geo_redundant_backup" {
  description = "Enable geo-redundant backup"
  type        = bool
}

variable "high_availability_mode" {
  description = "HA mode: ZoneRedundant or SameZone"
  type        = string
}

variable "availability_zone" {
  description = "Primary availability zone"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for private endpoint"
  type        = string
}

variable "vnet_id" {
  description = "VNet ID for DNS zone link"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}