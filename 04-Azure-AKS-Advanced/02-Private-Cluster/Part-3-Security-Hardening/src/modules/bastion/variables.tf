variable "resource_group_name" {
  type        = string
  description = "Name of the resource group"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "vm_name" {
  type        = string
  description = "Name of the bastion VM"
  default     = "vm-bastion"
}

variable "vm_size" {
  type        = string
  description = "Size of the bastion VM"
  default     = "Standard_B2s"
}

variable "admin_username" {
  type        = string
  description = "Admin username for the VM"
  default     = "azureuser"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for VM access"
}

variable "subnet_id" {
  type        = string
  description = "ID of the subnet for the bastion VM"
}

variable "azure_bastion_subnet_id" {
  type        = string
  description = "ID of the Azure Bastion subnet"
}

variable "bastion_name" {
  type        = string
  description = "Name of the Azure Bastion host"
  default     = "bastion-aks"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version to install kubectl for"
  default     = "v1.28.3"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default     = {}
}
