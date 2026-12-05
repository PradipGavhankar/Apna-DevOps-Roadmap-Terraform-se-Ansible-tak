# यह कार्यक्षेत्र कृत्रिम बुद्धि सेवा के जाँच अभिलेखों के लिए जगह देता है।
resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.name}-logs"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_days
  tags                = var.tags
}
output "workspace_id" { value = azurerm_log_analytics_workspace.this.id }
