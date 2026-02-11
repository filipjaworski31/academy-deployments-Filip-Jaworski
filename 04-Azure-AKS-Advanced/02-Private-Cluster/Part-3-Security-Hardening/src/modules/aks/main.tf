# User Assigned Identity for AKS
resource "azurerm_user_assigned_identity" "aks" {
  name                = "${var.cluster_name}-identity"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# AKS Private Cluster
resource "azurerm_kubernetes_cluster" "main" {
  name                    = var.cluster_name
  location                = var.location
  resource_group_name     = var.resource_group_name
  dns_prefix              = var.cluster_name
  kubernetes_version      = var.kubernetes_version
  private_cluster_enabled = true
  
  # Use System managed DNS zone to bypass IAM permission restrictions on the Service Principal
  # This allows AKS to create its own Private DNS Zone in the Node Resource Group
  private_dns_zone_id     = "System"

  # System node pool
  default_node_pool {
    name           = "system"
    node_count     = var.system_node_count
    vm_size        = "Standard_D2s_v3"
    vnet_subnet_id = var.subnet_system_id
    type           = "VirtualMachineScaleSets"
    tags           = var.tags
  }

  # Network configuration
  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    outbound_type     = "userAssignedNATGateway"
    service_cidr      = var.service_cidr
    dns_service_ip    = var.dns_service_ip
    load_balancer_sku = "standard"
  }

  # Use User Assigned Identity
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks.id]
  }

  tags = var.tags
}
 