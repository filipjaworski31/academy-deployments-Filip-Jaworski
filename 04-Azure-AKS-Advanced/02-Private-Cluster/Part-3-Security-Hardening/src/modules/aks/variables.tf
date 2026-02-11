variable "resource_group_name" {
  type        = string
  description = "Name of the resource group"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "cluster_name" {
  type        = string
  description = "Name of the AKS cluster"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version"
  default     = "1.28.3"
}

variable "vnet_id" {
  type        = string
  description = "ID of the virtual network"
}

variable "subnet_system_id" {
  type        = string
  description = "ID of the system subnet"
}

variable "subnet_workload_id" {
  type        = string
  description = "ID of the workload subnet"
}

variable "system_node_count" {
  type        = number
  description = "Number of nodes in system pool"
  default     = 1
}

variable "system_node_size" {
  type        = string
  description = "VM size for system nodes"
  default     = "Standard_D2s_v3"
}

variable "workload_node_count" {
  type        = number
  description = "Number of nodes in workload pool"
  default     = 0
}

variable "workload_node_size" {
  type        = string
  description = "VM size for workload nodes"
  default     = "Standard_D2s_v3"
}

variable "service_cidr" {
  type        = string
  description = "CIDR for Kubernetes services"
  default     = "10.1.0.0/16"
}

variable "dns_service_ip" {
  type        = string
  description = "IP address for DNS service (must be within service_cidr)"
  default     = "10.1.0.10"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default     = {}
}