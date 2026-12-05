# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = "${var.name_prefix}-${each.key}-snet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.virtual_network_name
  address_prefixes     = [each.value.address_prefix]
}
