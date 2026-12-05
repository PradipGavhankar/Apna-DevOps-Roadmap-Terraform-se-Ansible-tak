# यह पहचान आगे बनने वाली सेवा को गुप्त शब्द के बिना क्लाउड अधिकार देती है।
resource "azurerm_user_assigned_identity" "runtime" {
  name                = "${var.name}-runtime"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
output "identity_id" { value = azurerm_user_assigned_identity.runtime.id }
output "principal_id" { value = azurerm_user_assigned_identity.runtime.principal_id }
