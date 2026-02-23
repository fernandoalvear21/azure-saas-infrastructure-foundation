data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "main" {
  name                       = "kv-${var.environment}-${random_string.suffix.result}"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false  # Disabled for dev to avoid deployment issues
  
  # Network access restrictions
  network_acls {
    default_action = "Allow"  # Restrict in production
    bypass         = "AzureServices"
  }
  
  tags = var.common_tags
}

resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}

# Access policy for the current service principal/user
resource "azurerm_key_vault_access_policy" "terraform" {
  key_vault_id = azurerm_key_vault.main.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Get", "List", "Set", "Delete", "Recover", "Purge"
  ]
  
  certificate_permissions = [
    "Get", "List", "Create", "Import", "Update", "Delete"
  ]
}

# Access policy for VM managed identity - Created separately after VM deployment
# This will be added in a future iteration to avoid circular dependencies

# Store admin password as secret
resource "azurerm_key_vault_secret" "admin_password" {
  count = var.admin_password != null ? 1 : 0
  
  name         = "vm-admin-password"
  value        = var.admin_password
  key_vault_id = azurerm_key_vault.main.id
  
  depends_on = [azurerm_key_vault_access_policy.terraform]
  
  tags = var.common_tags
}