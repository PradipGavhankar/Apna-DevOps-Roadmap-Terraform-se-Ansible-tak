# यह कृत्रिम बुद्धि सेवा केवल निजी जाल से पहुँच योग्य रहती है।
resource "azurerm_cognitive_account" "model" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  kind                          = "OpenAI"
  sku_name                      = "S0"
  custom_subdomain_name         = var.name
  public_network_access_enabled = false
  local_auth_enabled            = false
  network_acls {
    default_action = "Deny"
    bypass         = "None"
  }
  tags = var.tags
}
resource "azurerm_private_dns_zone" "ai" {
  name                = "privatelink.openai.azure.com"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
resource "azurerm_private_dns_zone_virtual_network_link" "ai" {
  name                  = "${var.name}-ai-dns-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.ai.name
  virtual_network_id    = var.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}
resource "azurerm_private_endpoint" "ai" {
  name                = "${var.name}-ai-private"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  private_service_connection {
    name                           = "${var.name}-ai-connection"
    private_connection_resource_id = azurerm_cognitive_account.model.id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.ai.id]
  }
  tags = var.tags
}
resource "azurerm_role_assignment" "runtime_model_access" {
  scope                = azurerm_cognitive_account.model.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = var.runtime_principal_id
  principal_type       = "ServicePrincipal"
}
resource "azurerm_monitor_diagnostic_setting" "ai" {
  name                       = "${var.name}-diagnostics"
  target_resource_id         = azurerm_cognitive_account.model.id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log { category_group = "allLogs" }
  enabled_metric { category = "AllMetrics" }
}
output "ai_account_id" { value = azurerm_cognitive_account.model.id }
output "ai_endpoint" { value = azurerm_cognitive_account.model.endpoint }
