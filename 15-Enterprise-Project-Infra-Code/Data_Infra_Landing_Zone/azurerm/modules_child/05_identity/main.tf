# यह काम के लिए पासवर्ड रहित प्रबंधित पहचान बनाता है।
resource "azurerm_user_assigned_identity" "data_reader" {
  name                = "${var.name_prefix}-reader"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_role_assignment" "data_reader" {
  scope                = var.storage_account_id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.data_reader.principal_id
}
