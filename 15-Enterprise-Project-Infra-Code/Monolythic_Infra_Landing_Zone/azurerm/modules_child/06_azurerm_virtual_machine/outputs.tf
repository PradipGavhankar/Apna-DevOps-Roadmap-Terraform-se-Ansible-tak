# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "virtual_machine_id" {
  value = azurerm_linux_virtual_machine.this.id
}
