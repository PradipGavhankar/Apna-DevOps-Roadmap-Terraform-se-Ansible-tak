# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
data "azurerm_network_interface" "this" {
  name                = azurerm_network_interface.application.name
  resource_group_name = azurerm_network_interface.application.resource_group_name
}
