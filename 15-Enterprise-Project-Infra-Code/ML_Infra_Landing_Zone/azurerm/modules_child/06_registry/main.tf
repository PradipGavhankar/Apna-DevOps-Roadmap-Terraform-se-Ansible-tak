# यह निजी छवि भंडार बनाता है और इसमें कोई मॉडल चित्र नहीं रखता।
resource "azurerm_container_registry" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = "Premium"
  admin_enabled                 = false
  public_network_access_enabled = false
  anonymous_pull_enabled        = false
  quarantine_policy_enabled     = true
  retention_policy_in_days      = 30
  trust_policy_enabled          = true
  tags                          = var.tags
}
