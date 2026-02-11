include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/bastion"
}

dependency "networking" {
  config_path = "../networking"

  mock_outputs = {
    resource_group_name     = "rg-mock"
    subnet_bastion_id       = "/subscriptions/mock/resourceGroups/mock/providers/Microsoft.Network/virtualNetworks/mock/subnets/mock"
    subnet_azure_bastion_id = "/subscriptions/mock/resourceGroups/mock/providers/Microsoft.Network/virtualNetworks/mock/subnets/mock"
  }
}

inputs = {
  resource_group_name = dependency.networking.outputs.resource_group_name
  location            = "westeurope"

  vm_name        = "vm-bastion-aks"
  # CHANGE: Updated from Standard_B2s to Standard_D2s_v3 due to capacity restrictions
  vm_size        = "Standard_D2s_v3"
  admin_username = "azureuser"

  # SSH public key - IMPORTANT: Update this with your actual key!
  ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCPAKenN6N38cPJZG8s7BuPNlqbraOf7HUJCXqilYID9n3EqEMAL5kIR69P91gd79uWSLZcJbnIX1Etu+5GKWf8PRV8VmPTNp0lj8V/bXKIxf7i9K6t3IZu3kcdV54BiIO0P4ZkNy8Ebyu3VCqlwWG8J0omfe5HJYwsdZTKrz3S3NXjipK8A2r11FQ/qyRXe1wng9kF8gHzbwNCN+8GoNqZKHrwxaxRqQCf7k4nNLncMB1mtMf79LYfMCjOz6FygKSmoDf5zV1DC64tEkkoRXW46KmALanemyTodAaUhayWU5YtDZ/89PZ7k8R0AhLD8M219pjaYWxfjHMh4CGsFUn+WbgEyp0+E3XUOB7KlOGPQpFeDo5bXvDKla8ipyq0uz6H4f7o4TaYGC8m4J3Nb4wfMwZxihx+tbAcRegthNwmQY9jknddGWKn6fmgNBOZ/wDg8Ykt12GuDFUbL8ZfK9m3v77I70YGgv2nEvyQRRDQfmXpPcNhy56NpMuld8yXdVrsU/lUBAL23Tt7XKuHP60T57wxo50f+1NTw7+PnpK10vKIIoXnO9I85/lr4s6R8G8AwB6wg7mI0IhXaJc3z5DGhGD074q4YshMBVqj+t9GJn55Z7esMr+Z2dyo5h5KeKf5xhF9hKamgl2UyyezdVnASyzL2MWsM9r9JYZV6ZMfUw== filip@Filip"

  subnet_id               = dependency.networking.outputs.subnet_bastion_id
  azure_bastion_subnet_id = dependency.networking.outputs.subnet_azure_bastion_id

  bastion_name       = "bastion-aks-private-dev"
  kubernetes_version = "v1.28.3"

  tags = {
    project     = "aks-private-cluster"
    environment = "dev"
    managed_by  = "terragrunt"
    component   = "bastion"
  }
}