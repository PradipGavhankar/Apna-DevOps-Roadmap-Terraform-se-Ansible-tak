# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "application_gateway_id" {
  value = azurerm_application_gateway.this.id
}
