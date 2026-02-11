variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_name" {
  description = "Name of the VNet"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for VNet"
  type        = string
}

variable "gateway_subnet_cidr" {
  description = "CIDR for gateway subnet"
  type        = string
}

variable "aks_subnet_cidr" {
  description = "CIDR for AKS subnet"
  type        = string
}

variable "private_endpoints_subnet_cidr" {
  description = "CIDR for private endpoints subnet"
  type        = string
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
  default     = {}
}