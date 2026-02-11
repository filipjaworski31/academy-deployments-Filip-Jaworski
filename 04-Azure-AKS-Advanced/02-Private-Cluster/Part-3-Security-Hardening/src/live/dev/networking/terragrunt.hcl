include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/networking"
}

inputs = {
  resource_group_name = "rg-aks-private-dev"
  location            = "westeurope"
  vnet_name           = "vnet-aks-private-dev"
  
  vnet_address_space = ["10.0.0.0/16"]
  
  subnet_system_prefixes        = ["10.0.1.0/24"]
  subnet_workload_prefixes      = ["10.0.2.0/24"]
  subnet_bastion_prefixes       = ["10.0.3.0/24"]
  subnet_azure_bastion_prefixes = ["10.0.4.0/26"]
  
  nat_gateway_name = "nat-aks-private-dev"
  
  tags = {
    project     = "aks-private-cluster"
    environment = "dev"
    managed_by  = "terragrunt"
    component   = "networking"
  }
}
