# यह सुरक्षा कुंजी तक सीमित पहुँच वाली सेवा पहचान देता है।
resource "azurerm_user_assigned_identity" "this" {
  name                = "${var.name_prefix}-ml-identity"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
resource "azurerm_role_assignment" "key_access" {
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
}
