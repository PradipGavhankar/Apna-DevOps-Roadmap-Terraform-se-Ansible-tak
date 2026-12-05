# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "virtual_network_id" {
  value = azurerm_virtual_network.this.id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "virtual_network_name" {
  value = azurerm_virtual_network.this.name
}
