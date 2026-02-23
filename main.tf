terraform {
  required_version = ">=1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=4.1.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">=3.4.0"
    }
  }

  backend "azurerm" {
    # Backend configuration will be provided during init
    # terraform init -backend-config=backend.conf
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.common_tags
}

module "network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  environment         = var.environment
  common_tags         = var.common_tags
}

module "security" {
  source                   = "./modules/security"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  subnet_app_id            = module.network.subnet_app_id
  environment              = var.environment
  project_name             = var.project_name
  common_tags              = var.common_tags
  allowed_ssh_cidrs        = var.allowed_ssh_cidrs
  application_port         = var.application_port
  admin_password           = var.admin_password
}

module "vm" {
  source              = "./modules/vm"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  subnet_app_id       = module.network.subnet_app_id
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  ssh_public_key      = var.ssh_public_key
  vm_size             = var.vm_size
  storage_type        = var.storage_type
  environment         = var.environment
  common_tags         = var.common_tags
  key_vault_name      = module.security.key_vault_name
  application_port    = var.application_port
}