# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "resource_group_id" {
  value = azurerm_resource_group.this.id
}
