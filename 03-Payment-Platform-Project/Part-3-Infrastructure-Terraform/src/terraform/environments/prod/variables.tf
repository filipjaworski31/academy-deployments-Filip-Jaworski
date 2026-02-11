variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "westeurope"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

# Networking variables
variable "vnet_name" {
  description = "Name of the Virtual Network"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for VNet"
  type        = string
  default     = "10.0.0.0/16"
}

variable "gateway_subnet_cidr" {
  description = "CIDR block for Application Gateway subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "aks_subnet_cidr" {
  description = "CIDR block for AKS subnet"
  type        = string
  default     = "10.0.0.0/23"
}

variable "private_endpoints_subnet_cidr" {
  description = "CIDR block for private endpoints subnet"
  type        = string
  default     = "10.0.3.0/24"
}

# ACR variables
variable "acr_name" {
  description = "Name of Azure Container Registry"
  type        = string
}

variable "acr_sku" {
  description = "SKU for Azure Container Registry"
  type        = string
  default     = "Basic"
}

# Key Vault variables
variable "keyvault_name" {
  description = "Name of Key Vault"
  type        = string
}

# PostgreSQL variables
variable "postgresql_name" {
  description = "Name of PostgreSQL Flexible Server"
  type        = string
}

variable "postgres_admin_login" {
  description = "PostgreSQL administrator login"
  type        = string
  default     = "psqladmin"
}

variable "postgres_admin_password" {
  description = "PostgreSQL administrator password"
  type        = string
  sensitive   = true
}

variable "postgres_sku_name" {
  description = "SKU name for PostgreSQL Flexible Server"
  type        = string
  default     = "B_Standard_B1ms"
}

variable "postgres_storage_mb" {
  description = "Storage size in MB for PostgreSQL"
  type        = number
  default     = 32768
}

# VM Database variables (Part 4)
variable "vm_database_size" {
  description = "Azure VM SKU for database server"
  type        = string
  default     = "Standard_D2s_v3"
  
  validation {
    condition     = can(regex("^Standard_[ABDEFGH][0-9]+", var.vm_database_size))
    error_message = "VM size must be a valid Azure VM SKU (e.g., Standard_B1s, Standard_D2s_v3)"
  }
}

variable "vm_admin_username" {
  description = "VM administrator username"
  type        = string
  default     = "azureuser"
}

variable "vm_admin_ssh_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "vm_database_disk_size_gb" {
  description = "Size of managed disk for PostgreSQL data"
  type        = number
  default     = 32
  
  validation {
    condition     = var.vm_database_disk_size_gb >= 32 && var.vm_database_disk_size_gb <= 32767
    error_message = "Disk size must be between 32GB and 32TB"
  }
}

variable "vm_database_disk_type" {
  description = "Storage type for database disk"
  type        = string
  default     = "StandardSSD_LRS"
  
  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "Premium_LRS"], var.vm_database_disk_type)
    error_message = "Disk type must be Standard_LRS, StandardSSD_LRS, or Premium_LRS"
  }
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Project     = "FinPay"
    ManagedBy   = "Terraform"
    Environment = "Production"
  }
}
