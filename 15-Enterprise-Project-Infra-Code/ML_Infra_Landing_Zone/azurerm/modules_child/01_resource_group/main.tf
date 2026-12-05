# यह वातावरण के संसाधनों को एक साथ रखता है।
resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.tags
}
