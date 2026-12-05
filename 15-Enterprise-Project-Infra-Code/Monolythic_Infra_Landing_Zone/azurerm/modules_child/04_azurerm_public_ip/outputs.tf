# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "nat_public_ip_id" {
  value = azurerm_public_ip.nat.id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "nat_public_ip_address" {
  value = azurerm_public_ip.nat.ip_address
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "app_gateway_public_ip_id" {
  value = azurerm_public_ip.app_gateway.id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "app_gateway_public_ip_address" {
  value = azurerm_public_ip.app_gateway.ip_address
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "app_gateway_public_ip_fqdn" {
  value = azurerm_public_ip.app_gateway.fqdn
}
