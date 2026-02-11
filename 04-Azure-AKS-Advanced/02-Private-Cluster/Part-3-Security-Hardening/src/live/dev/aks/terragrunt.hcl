include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/aks"
}

dependency "networking" {
  config_path = "../networking"

  mock_outputs = {
    resource_group_name = "rg-mock"
    vnet_id             = "/subscriptions/mock/resourceGroups/mock/providers/Microsoft.Network/virtualNetworks/mock"
    subnet_system_id    = "/subscriptions/mock/resourceGroups/mock/providers/Microsoft.Network/virtualNetworks/mock/subnets/mock"
    subnet_workload_id  = "/subscriptions/mock/resourceGroups/mock/providers/Microsoft.Network/virtualNetworks/mock/subnets/mock"
  }
}

inputs = {
  resource_group_name = dependency.networking.outputs.resource_group_name
  location            = "westeurope"
  cluster_name        = "aks-private-dev"
  
  kubernetes_version  = "1.33"

  vnet_id            = dependency.networking.outputs.vnet_id
  subnet_system_id   = dependency.networking.outputs.subnet_system_id
  subnet_workload_id = dependency.networking.outputs.subnet_workload_id

  system_node_count = 1
  system_node_size  = "Standard_D2s_v3"

  service_cidr   = "10.1.0.0/16"
  dns_service_ip = "10.1.0.10"

  tags = {
    project     = "aks-private-cluster"
    environment = "dev"
    managed_by  = "terragrunt"
    component   = "aks"
  }
}
