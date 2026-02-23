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

variable "project_name" {
  description = "Project name for naming resources"
  type        = string
  default     = "saas-foundation"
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

variable "allowed_ssh_cidrs" {
  description = "List of CIDR blocks allowed for SSH access"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # Default to all IPs - CHANGE IN PRODUCTION!
  
  validation {
    condition = length(var.allowed_ssh_cidrs) > 0
    error_message = "At least one CIDR block must be specified for SSH access."
  }
}

variable "application_port" {
  description = "Custom application port to allow through firewall"
  type        = number
  default     = null
}

variable "vm_identity_principal_id" {
  description = "Principal ID of the VM managed identity for Key Vault access"
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Admin password to store in Key Vault"
  type        = string
  sensitive   = true
  default     = null
}