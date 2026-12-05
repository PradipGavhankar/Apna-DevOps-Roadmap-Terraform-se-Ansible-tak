# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "nat_gateway_id" {
  value = azurerm_nat_gateway.this.id
}
