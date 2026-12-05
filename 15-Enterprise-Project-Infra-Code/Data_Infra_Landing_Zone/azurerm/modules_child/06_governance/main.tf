# यह निजी Microsoft Purview खाता बनाता है; सूची की जाँच अपने आप नहीं चलती।
resource "azurerm_purview_account" "main" {
  name                        = var.purview_name
  resource_group_name         = var.resource_group_name
  location                    = var.location
  managed_resource_group_name = var.managed_resource_group_name
  public_network_enabled      = false
  identity { type = "SystemAssigned" }
  tags = var.tags
}
