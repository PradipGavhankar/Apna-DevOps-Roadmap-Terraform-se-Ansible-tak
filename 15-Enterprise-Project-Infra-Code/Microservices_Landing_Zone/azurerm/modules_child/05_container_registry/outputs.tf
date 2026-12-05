# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "registry_id" {
  value = azurerm_container_registry.this.id
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "login_server" {
  value = azurerm_container_registry.this.login_server
}
