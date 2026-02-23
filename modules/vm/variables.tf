variable "resource_group_name" {
  description = "Nombre del resource group de Azure"
  type        = string
}

variable "location" {
  description = "Ubicación de los recursos"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "subnet_app_id" {
  description = "ID de la subred de la aplicación"
  type        = string
}

variable "admin_username" {
  description = "Nombre de usuario administrador"
  type        = string
}

variable "admin_password" {
  description = "Contraseña del usuario administrador (only for dev/staging)"
  type        = string
  sensitive   = true
  default     = null
}

variable "ssh_public_key" {
  description = "SSH public key for secure access (recommended for production)"
  type        = string
  sensitive   = true
  default     = null
}

variable "vm_size" {
  description = "Size of the virtual machine"
  type        = string
  default     = "Standard_B1s"
}

variable "storage_type" {
  description = "Storage account type for OS disk"
  type        = string
  default     = "Standard_LRS"
}

variable "disk_encryption_set_id" {
  description = "Disk encryption set ID for production environments"
  type        = string
  default     = null
}

variable "key_vault_name" {
  description = "Name of the Key Vault for secret access"
  type        = string
  default     = null
}

variable "application_port" {
  description = "Port where the web application runs"
  type        = number
  default     = 3000
}