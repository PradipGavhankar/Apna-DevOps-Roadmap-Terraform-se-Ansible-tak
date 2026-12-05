# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "virtual_network_name" {
  value = azurerm_virtual_network.this.name
}
