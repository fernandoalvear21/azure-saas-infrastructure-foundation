# Network Security Group with strict rules
resource "azurerm_network_security_group" "app" {
    name                    = "nsg-application-${var.environment}"
    location                = var.location
    resource_group_name     = var.resource_group_name
    tags                    = var.common_tags

    # HTTPS Traffic (Production ready)
    security_rule {
        name                        = "AllowHTTPS"
        priority                    = 100
        direction                   = "Inbound"
        access                      = "Allow"
        protocol                    = "Tcp"
        source_port_range           = "*"
        destination_port_range      = "443"
        source_address_prefix       = "Internet"
        destination_address_prefix  = "*"
        description                 = "Allow HTTPS traffic from Internet"
    }

    # HTTP Traffic (redirects to HTTPS)
    security_rule {
        name                        = "AllowHTTP"
        priority                    = 200
        direction                   = "Inbound"
        access                      = "Allow"
        protocol                    = "Tcp"
        source_port_range           = "*"
        destination_port_range      = "80"
        source_address_prefix       = "Internet"
        destination_address_prefix  = "*"
        description                 = "Allow HTTP traffic (redirects to HTTPS)"
    }

    # SSH Access (Restricted to specific CIDRs)
    security_rule {
        name                         = "AllowSSH"
        priority                     = 300
        direction                    = "Inbound"
        access                       = "Allow"
        protocol                     = "Tcp"
        source_port_range            = "*"
        destination_port_range       = "22"
        source_address_prefixes      = var.allowed_ssh_cidrs
        destination_address_prefix   = "*"
        description                  = "Allow SSH from specified IP ranges only"
    }

    # Application port (if different from 80/443)
    dynamic "security_rule" {
        for_each = var.application_port != null && var.application_port != 80 && var.application_port != 443 ? [1] : []
        content {
            name                        = "AllowApplication"
            priority                    = 400
            direction                   = "Inbound"
            access                      = "Allow"
            protocol                    = "Tcp"
            source_port_range           = "*"
            destination_port_range      = var.application_port
            source_address_prefix       = "Internet"
            destination_address_prefix  = "*"
            description                 = "Allow traffic to application port"
        }
    }

    # Deny all other inbound traffic
    security_rule {
        name                        = "DenyAllInbound"
        priority                    = 4000
        direction                   = "Inbound"
        access                      = "Deny"
        protocol                    = "*"
        source_port_range           = "*"
        destination_port_range      = "*"
        source_address_prefix       = "*"
        destination_address_prefix  = "*"
        description                 = "Deny all other inbound traffic"
    }
}

# Associate NSG with subnet
resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = var.subnet_app_id
  network_security_group_id = azurerm_network_security_group.app.id
}

# Key Vault for secure secret management
module "keyvault" {
  source = "./keyvault"
  
  resource_group_name       = var.resource_group_name
  location                  = var.location
  environment              = var.environment
  project_name             = var.project_name
  common_tags              = var.common_tags
  vm_identity_principal_id = var.vm_identity_principal_id
  admin_password           = var.admin_password
}