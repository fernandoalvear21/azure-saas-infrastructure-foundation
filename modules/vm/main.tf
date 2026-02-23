# Public IP for the application
resource "azurerm_public_ip" "app" {
  name                = "pip-application-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.common_tags
}

# User-assigned managed identity for Key Vault access
resource "azurerm_user_assigned_identity" "app" {
  name                = "id-application-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.common_tags
}

# Network interface for the VM
resource "azurerm_network_interface" "app" {
  name                = "nic-application-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.common_tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_app_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.app.id
  }
}

# Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "app" {
  name                = "vm-application-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size
  admin_username      = var.admin_username
  
  # Use SSH key authentication in production
  disable_password_authentication = var.environment == "prod" ? true : false
  
  # Only set password for dev/staging
  admin_password = var.environment != "prod" ? var.admin_password : null
  
  tags = var.common_tags
  
  # Assign managed identity
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.app.id]
  }

  network_interface_ids = [
    azurerm_network_interface.app.id,
  ]
  
  # SSH public key for production
  dynamic "admin_ssh_key" {
    for_each = var.ssh_public_key != null ? [1] : []
    content {
      username   = var.admin_username
      public_key = var.ssh_public_key
    }
  }

  os_disk {
    caching              = "ReadWrite" 
    storage_account_type = var.storage_type
    name                 = "osdisk-application-${var.environment}"
    
    # Encryption for production
    disk_encryption_set_id = var.environment == "prod" ? var.disk_encryption_set_id : null
  }
  
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  
  # Cloud-init configuration
  custom_data = base64encode(templatefile("${path.module}/cloud-init-webapp.yaml", {
    admin_username    = var.admin_username
    key_vault_name   = var.key_vault_name
    application_port = var.application_port
    environment      = var.environment
  }))
  
  # Boot diagnostics for troubleshooting
  boot_diagnostics {
    storage_account_uri = null  # Uses managed storage
  }
}