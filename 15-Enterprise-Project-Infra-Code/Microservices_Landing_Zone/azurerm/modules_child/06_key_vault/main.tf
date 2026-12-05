# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर सुरक्षित व्यवस्था देता है।
data "azurerm_client_config" "current" {}
# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "azurerm_key_vault" "this" {
  name                       = substr(replace("${var.name_prefix}-kv", "-", ""), 0, 24)
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = true
  soft_delete_retention_days = 90
  tags                       = var.common_tags
}
