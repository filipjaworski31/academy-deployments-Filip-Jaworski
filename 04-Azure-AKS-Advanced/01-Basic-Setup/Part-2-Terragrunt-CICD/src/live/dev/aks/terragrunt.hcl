# Include root configuration
include "root" {
  path = find_in_parent_folders()
}

# Terraform module source
terraform {
  source = "../../../modules/aks"
}

# Local variables
locals {
  environment = "dev"
  project     = "aks-cluster"
}

# AKS-specific inputs
inputs = {
  cluster_name        = "aks-${local.environment}-cluster"
  location            = "westeurope"
  resource_group_name = "rg-aks-${local.environment}"
  node_count          = 1
  
  vm_size             = "Standard_D2s_v3"
  
  kubernetes_version  = null  # Use latest stable
  
  tags = {
    project     = local.project
    environment = local.environment
    managed_by  = "terragrunt"
    owner       = "filip"
  }
}