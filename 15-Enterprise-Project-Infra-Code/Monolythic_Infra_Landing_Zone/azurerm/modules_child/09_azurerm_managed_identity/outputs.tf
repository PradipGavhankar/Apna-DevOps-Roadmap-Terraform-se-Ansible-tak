# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "identity_id" { value = azurerm_user_assigned_identity.this.id }
# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "principal_id" { value = azurerm_user_assigned_identity.this.principal_id }
