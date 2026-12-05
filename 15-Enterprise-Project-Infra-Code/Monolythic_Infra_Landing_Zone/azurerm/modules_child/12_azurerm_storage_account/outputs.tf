# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "storage_account_name" {
  value = azurerm_storage_account.this.name
}
