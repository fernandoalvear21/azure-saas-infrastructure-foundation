output "app_private_ip" {
  description = "Private IP address of the application VM"
  value       = azurerm_network_interface.app.private_ip_address
}

output "app_public_ip" {
  description = "Public IP address of the application VM"
  value       = azurerm_public_ip.app.ip_address
}

output "app_nic_id" {
  description = "Network interface ID of the application VM"
  value       = azurerm_network_interface.app.id
}

output "vm_id" {
  description = "ID of the virtual machine"
  value       = azurerm_linux_virtual_machine.app.id
}

output "managed_identity_principal_id" {
  description = "Principal ID of the VM managed identity"
  value       = azurerm_user_assigned_identity.app.principal_id
}

output "managed_identity_id" {
  description = "ID of the VM managed identity"
  value       = azurerm_user_assigned_identity.app.id
}