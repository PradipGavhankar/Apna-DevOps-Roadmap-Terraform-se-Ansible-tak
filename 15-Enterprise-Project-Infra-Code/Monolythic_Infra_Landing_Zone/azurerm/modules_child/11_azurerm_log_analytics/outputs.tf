# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "workspace_id" {
  value = azurerm_log_analytics_workspace.this.id
}
