# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
data "azurerm_platform_image" "ubuntu" {
  location  = var.location
  publisher = "Canonical"
  offer     = "0001-com-ubuntu-server-jammy"
  sku       = "22_04-lts-gen2"
}
