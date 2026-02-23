output "app_private_ip" {
  description = "IP privada de la VM de la aplicación"
  value       = module.vm.app_private_ip
}

output "app_public_ip" {
  description = "IP pública de la VM de la aplicación"
  value       = module.vm.app_public_ip
}

output "application_url" {
  description = "URL de la aplicación web"
  value       = "https://${module.vm.app_public_ip}"
}

output "health_check_url" {
  description = "URL del health check de la aplicación"
  value       = "https://${module.vm.app_public_ip}/health"
}

output "key_vault_name" {
  description = "Nombre del Key Vault para secrets"
  value       = module.security.key_vault_name
  sensitive   = true
}

output "resource_group_name" {
  description = "Nombre del resource group creado"
  value       = azurerm_resource_group.main.name
}

output "environment" {
  description = "Environment desplegado"
  value       = var.environment
}