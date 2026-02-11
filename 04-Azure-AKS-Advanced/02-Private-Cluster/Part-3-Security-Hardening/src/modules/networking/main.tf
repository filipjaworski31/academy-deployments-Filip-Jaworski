# Resource Group
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  
  tags = var.tags
}

# Virtual Network
resource "azurerm_virtual_network" "main" {
  name                = var.vnet_name
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = var.vnet_address_space
  
  tags = var.tags
}

# System subnet (for AKS system node pool)
resource "azurerm_subnet" "system" {
  name                 = var.subnet_system_name
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_system_prefixes
}

# Workload subnet (for AKS user node pool)
resource "azurerm_subnet" "workload" {
  name                 = var.subnet_workload_name
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_workload_prefixes
}

# Bastion subnet (for management VM)
resource "azurerm_subnet" "bastion" {
  name                 = var.subnet_bastion_name
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_bastion_prefixes
}

# Azure Bastion subnet (required exact name)
resource "azurerm_subnet" "azure_bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.subnet_azure_bastion_prefixes
}

# NAT Gateway Public IP
resource "azurerm_public_ip" "nat" {
  name                = "${var.nat_gateway_name}-pip"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
  
  tags = var.tags
}

# NAT Gateway
resource "azurerm_nat_gateway" "main" {
  name                = var.nat_gateway_name
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  sku_name            = "Standard"
  
  tags = var.tags
}

# Associate NAT Gateway with Public IP
resource "azurerm_nat_gateway_public_ip_association" "main" {
  nat_gateway_id       = azurerm_nat_gateway.main.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

# Associate NAT Gateway with System Subnet
resource "azurerm_subnet_nat_gateway_association" "system" {
  subnet_id      = azurerm_subnet.system.id
  nat_gateway_id = azurerm_nat_gateway.main.id
}

# Associate NAT Gateway with Workload Subnet
resource "azurerm_subnet_nat_gateway_association" "workload" {
  subnet_id      = azurerm_subnet.workload.id
  nat_gateway_id = azurerm_nat_gateway.main.id
}

# Route Table for UDR
resource "azurerm_route_table" "aks" {
  name                = "${var.vnet_name}-rt"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  
  tags = var.tags
}

# Route for internet traffic
resource "azurerm_route" "internet" {
  name                   = "internet-via-nat"
  resource_group_name    = azurerm_resource_group.main.name
  route_table_name       = azurerm_route_table.aks.name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "Internet"
}

# Associate Route Table with System Subnet
resource "azurerm_subnet_route_table_association" "system" {
  subnet_id      = azurerm_subnet.system.id
  route_table_id = azurerm_route_table.aks.id
}

# Associate Route Table with Workload Subnet
resource "azurerm_subnet_route_table_association" "workload" {
  subnet_id      = azurerm_subnet.workload.id
  route_table_id = azurerm_route_table.aks.id
}

# Network Security Group for AKS
resource "azurerm_network_security_group" "aks" {
  name                = "${var.vnet_name}-aks-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  
  tags = var.tags
}

# NSG Rule: Allow VNet traffic
resource "azurerm_network_security_rule" "allow_vnet" {
  name                        = "AllowVnetInbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.aks.name
}

# NSG Rule: Allow Azure Load Balancer
resource "azurerm_network_security_rule" "allow_lb" {
  name                        = "AllowAzureLoadBalancerInbound"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "AzureLoadBalancer"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.aks.name
}

# Associate NSG with System Subnet
resource "azurerm_subnet_network_security_group_association" "system" {
  subnet_id                 = azurerm_subnet.system.id
  network_security_group_id = azurerm_network_security_group.aks.id
}

# Associate NSG with Workload Subnet
resource "azurerm_subnet_network_security_group_association" "workload" {
  subnet_id                 = azurerm_subnet.workload.id
  network_security_group_id = azurerm_network_security_group.aks.id
}
