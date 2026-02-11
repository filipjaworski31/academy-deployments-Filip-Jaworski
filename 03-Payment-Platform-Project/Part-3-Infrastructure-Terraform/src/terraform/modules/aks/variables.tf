variable "cluster_name" {
  description = "Name of AKS cluster"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for AKS"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for AKS"
  type        = string
}

variable "system_node_vm_size" {
  description = "VM size for system nodes"
  type        = string
}

variable "system_node_count" {
  description = "Initial count of system nodes"
  type        = number
}

variable "system_node_min_count" {
  type = number
}

variable "system_node_max_count" {
  type = number
}

variable "app_node_vm_size" {
  description = "VM size for app nodes"
  type        = string
}

variable "app_node_count" {
  type = number
}

variable "app_node_min_count" {
  type = number
}

variable "app_node_max_count" {
  type = number
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}