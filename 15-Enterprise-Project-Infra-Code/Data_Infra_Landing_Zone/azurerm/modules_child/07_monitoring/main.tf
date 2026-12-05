# यह निगरानी के लिए 90 दिन वाला Log Analytics कार्यक्षेत्र बनाता है।
resource "azurerm_log_analytics_workspace" "main" {
  name                       = "${var.name_prefix}-logs"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  sku                        = "PerGB2018"
  retention_in_days          = 90
  internet_ingestion_enabled = false
  internet_query_enabled     = false
  tags                       = var.tags
}
