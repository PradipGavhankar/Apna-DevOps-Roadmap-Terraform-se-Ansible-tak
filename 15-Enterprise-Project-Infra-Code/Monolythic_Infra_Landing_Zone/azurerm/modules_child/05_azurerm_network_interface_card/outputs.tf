# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "network_interface_id" {
  value = azurerm_network_interface.application.id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "private_ip_address" {
  value = azurerm_network_interface.application.private_ip_address
}
