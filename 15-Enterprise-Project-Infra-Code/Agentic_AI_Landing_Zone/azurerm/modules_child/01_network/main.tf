# यह खंड अलग संसाधन समूह में चलाने की सेवा और निजी सेवा-बिंदुओं का जाल बनाता है।
resource "azurerm_resource_group" "this" {
  name     = var.name
  location = var.location
  tags     = var.tags
}
resource "azurerm_virtual_network" "this" {
  name                = "${var.name}-vnet"
  address_space       = [var.vnet_cidr]
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags
}
resource "azurerm_subnet" "runtime" {
  name                 = "runtime"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [var.runtime_subnet_cidr]
}
resource "azurerm_subnet" "private_endpoints" {
  name                              = "private-endpoints"
  resource_group_name               = azurerm_resource_group.this.name
  virtual_network_name              = azurerm_virtual_network.this.name
  address_prefixes                  = [var.private_endpoint_subnet_cidr]
  private_endpoint_network_policies = "Disabled"
}
output "resource_group_name" { value = azurerm_resource_group.this.name }
output "resource_group_id" { value = azurerm_resource_group.this.id }
output "vnet_id" { value = azurerm_virtual_network.this.id }
output "private_endpoint_subnet_id" { value = azurerm_subnet.private_endpoints.id }
output "runtime_subnet_id" { value = azurerm_subnet.runtime.id }
