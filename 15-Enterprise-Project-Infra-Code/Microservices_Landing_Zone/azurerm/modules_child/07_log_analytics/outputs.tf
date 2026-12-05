# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "workspace_id" {
  value = azurerm_log_analytics_workspace.this.id
}
