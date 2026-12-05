# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.common_tags
}
