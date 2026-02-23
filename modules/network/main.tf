resource "azurerm_virtual_network" "this" {
    name                = "${var.vnet_name}-${var.environment}"
    address_space       = ["10.207.21.0/24"]
    location            = var.location
    resource_group_name = var.resource_group_name
    tags                = var.common_tags
}

resource "azurerm_subnet" "app" {
    name                 = "${var.subnet_app_name}-${var.environment}"
    resource_group_name  = var.resource_group_name
    virtual_network_name = azurerm_virtual_network.this.name
    address_prefixes     = ["10.207.21.0/26"] 
}