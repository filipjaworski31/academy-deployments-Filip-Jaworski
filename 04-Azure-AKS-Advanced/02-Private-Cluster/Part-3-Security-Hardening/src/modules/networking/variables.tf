variable "resource_group_name" {
  type        = string
  description = "Name of the resource group"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "vnet_name" {
  type        = string
  description = "Name of the virtual network"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for VNet"
  default     = ["10.0.0.0/16"]
}

variable "subnet_system_name" {
  type        = string
  description = "Name of the system subnet"
  default     = "snet-aks-system"
}

variable "subnet_system_prefixes" {
  type        = list(string)
  description = "Address prefixes for system subnet"
  default     = ["10.0.1.0/24"]
}

variable "subnet_workload_name" {
  type        = string
  description = "Name of the workload subnet"
  default     = "snet-aks-workload"
}

variable "subnet_workload_prefixes" {
  type        = list(string)
  description = "Address prefixes for workload subnet"
  default     = ["10.0.2.0/24"]
}

variable "subnet_bastion_name" {
  type        = string
  description = "Name of the bastion VM subnet"
  default     = "snet-bastion-vm"
}

variable "subnet_bastion_prefixes" {
  type        = list(string)
  description = "Address prefixes for bastion VM subnet"
  default     = ["10.0.3.0/24"]
}

variable "subnet_azure_bastion_prefixes" {
  type        = list(string)
  description = "Address prefixes for Azure Bastion subnet"
  default     = ["10.0.4.0/26"]
}

variable "nat_gateway_name" {
  type        = string
  description = "Name of the NAT Gateway"
  default     = "nat-aks-outbound"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default     = {}
}