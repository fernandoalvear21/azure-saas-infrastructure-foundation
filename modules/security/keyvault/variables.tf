variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "project_name" {
  description = "Project name for naming"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "vm_identity_principal_id" {
  description = "Principal ID of the VM managed identity"
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Admin password to store in Key Vault"
  type        = string
  sensitive   = true
  default     = null
}