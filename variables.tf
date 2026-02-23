variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "project_name" {
  description = "Name of the project/application"
  type        = string
  default     = "saas-foundation"
}

variable "resource_group_name" {
  description = "Nombre del resource group de Azure"
  type        = string
  default     = "rg-saas-foundation"
}

variable "location" {
  description = "Ubicación de los recursos"
  type        = string
  default     = "East US"
}

variable "admin_username" {
  description = "Usuario administrador de las VMs"
  type        = string
  default     = "azureuser"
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

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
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

variable "application_port" {
  description = "Port where the web application runs"
  type        = number
  default     = 3000
}

variable "allowed_ssh_cidrs" {
  description = "List of CIDR blocks allowed for SSH access"
  type        = list(string)
  default     = ["0.0.0.0/0"] # CHANGE THIS IN PRODUCTION!

  validation {
    condition     = length(var.allowed_ssh_cidrs) > 0
    error_message = "At least one CIDR block must be specified for SSH access."
  }
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Project     = "saas-foundation"
    ManagedBy   = "terraform"
  }
}