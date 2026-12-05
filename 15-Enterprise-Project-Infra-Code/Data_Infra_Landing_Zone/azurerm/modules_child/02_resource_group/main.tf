# यह सभी Azure संसाधनों के लिए साझा समूह बनाता है।
resource "azurerm_resource_group" "main" {
  name     = "${var.name_prefix}-rg"
  location = var.location
  tags     = var.tags
}
