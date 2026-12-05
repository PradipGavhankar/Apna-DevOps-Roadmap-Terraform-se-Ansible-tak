# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "identity_id" {
  value = azurerm_user_assigned_identity.this.id
}
