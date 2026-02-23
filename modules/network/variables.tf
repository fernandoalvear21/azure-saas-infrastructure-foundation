variable "resource_group_name" {
    description = "Nombre del resource group de Azure"
    type        = string
}

variable "location" {
    description = "Ubicación de los recursos"
    type        = string
    default     = "East US"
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

variable "vnet_name" {
    description = "Nombre de la vnet"
    type        = string 
    default     = "vnet-saas-foundation"
}

variable "subnet_app_name" {
    description = "Nombre de la subred para la app"
    type        = string
    default     = "subnet-application"
}