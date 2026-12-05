# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "app_gateway_nsg_id" {
  value = azurerm_network_security_group.app_gateway.id
}
