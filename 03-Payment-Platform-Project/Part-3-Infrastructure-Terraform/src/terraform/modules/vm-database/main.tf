# Network Interface for PostgreSQL VM
resource "azurerm_network_interface" "postgres_vm" {
  name                = "nic-postgres-vm-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

# Network Security Group for PostgreSQL VM
resource "azurerm_network_security_group" "postgres_vm" {
  name                = "nsg-postgres-vm-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# NSG Rule: Allow PostgreSQL from AKS subnet
resource "azurerm_network_security_rule" "allow_postgres_from_aks" {
  name                        = "AllowPostgreSQLFromAKS"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "5432"
  source_address_prefix       = "10.0.0.0/23"  # AKS subnet CIDR
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.postgres_vm.name
}

# NSG Rule: Allow SSH from anywhere (temporary, for setup)
resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "AllowSSH"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"  # TODO: Restrict to specific IP in production
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.postgres_vm.name
}

# NSG Rule: Allow outbound HTTPS for package updates
resource "azurerm_network_security_rule" "allow_outbound_https" {
  name                        = "AllowOutboundHTTPS"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.postgres_vm.name
}

# Associate NSG with NIC
resource "azurerm_network_interface_security_group_association" "postgres_vm" {
  network_interface_id      = azurerm_network_interface.postgres_vm.id
  network_security_group_id = azurerm_network_security_group.postgres_vm.id
}

# Managed Disk for PostgreSQL data
resource "azurerm_managed_disk" "postgres_data" {
  name                 = "disk-postgres-data-${var.environment}"
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = var.disk_type
  create_option        = "Empty"
  disk_size_gb         = var.disk_size_gb

  tags = var.tags
}

# Render cloud-init template with postgres password
data "template_file" "cloud_init" {
  template = file("${path.module}/cloud-init.yaml")
  
  vars = {
    postgres_password = var.postgres_admin_password
  }
}

# PostgreSQL Virtual Machine
resource "azurerm_linux_virtual_machine" "postgres_vm" {
  name                  = "vm-postgres-${var.environment}"
  location              = var.location
  resource_group_name   = var.resource_group_name
  network_interface_ids = [azurerm_network_interface.postgres_vm.id]
  size                  = var.vm_size

  # Auto-shutdown to save costs in dev
  tags = merge(
    var.tags,
    var.environment == "dev" ? {
      "AutoShutdownSchedule" = "19:00->08:00"
    } : {}
  )

  # OS Disk
  os_disk {
    name                 = "osdisk-postgres-${var.environment}"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Ubuntu 22.04 LTS
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # Admin user configuration
  admin_username                  = var.admin_username
  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_key
  }

  # Cloud-init configuration
  custom_data = base64encode(data.template_file.cloud_init.rendered)

  # Boot diagnostics
  boot_diagnostics {
    storage_account_uri = null  # Use managed storage account
  }
}

# Attach data disk to VM
resource "azurerm_virtual_machine_data_disk_attachment" "postgres_data" {
  managed_disk_id    = azurerm_managed_disk.postgres_data.id
  virtual_machine_id = azurerm_linux_virtual_machine.postgres_vm.id
  lun                = 0
  caching            = "ReadWrite"
}
