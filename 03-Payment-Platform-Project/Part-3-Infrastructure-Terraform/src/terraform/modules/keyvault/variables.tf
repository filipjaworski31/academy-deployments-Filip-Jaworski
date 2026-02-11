variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "keyvault_name" {
  description = "Key Vault name (3-24 chars, alphanumeric and hyphens)"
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

variable "aks_identity_object_id" {
  description = "AKS kubelet identity object ID"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}