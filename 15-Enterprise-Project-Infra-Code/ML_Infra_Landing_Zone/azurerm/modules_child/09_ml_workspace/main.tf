# यह Azure कार्यस्थल बनाता है, कोई प्रशिक्षण या मॉडल तैनाती नहीं।
resource "azurerm_machine_learning_workspace" "this" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  application_insights_id       = var.application_insights_id
  key_vault_id                  = var.key_vault_id
  storage_account_id            = var.storage_account_id
  container_registry_id         = var.container_registry_id
  public_network_access_enabled = false
  high_business_impact          = false
  identity {
    type         = "SystemAssigned, UserAssigned"
    identity_ids = [var.identity_id]
  }
  encryption {
    key_vault_id              = var.key_vault_id
    key_id                    = var.key_id
    user_assigned_identity_id = var.identity_id
  }
  tags = var.tags
}
