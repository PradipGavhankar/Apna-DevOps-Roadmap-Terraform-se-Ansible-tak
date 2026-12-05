# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "subnet_ids" {
  value = { for name, subnet in azurerm_subnet.this : name => subnet.id }
}
