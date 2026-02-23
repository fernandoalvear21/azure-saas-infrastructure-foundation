output "vnet_id" {
    value = azurerm_virtual_network.this.id
}

output "subnet_app_id" {
  value = azurerm_subnet.app.id
}
