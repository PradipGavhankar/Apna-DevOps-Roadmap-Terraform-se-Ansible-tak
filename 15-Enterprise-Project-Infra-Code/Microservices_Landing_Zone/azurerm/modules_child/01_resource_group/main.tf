# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.common_tags
}
