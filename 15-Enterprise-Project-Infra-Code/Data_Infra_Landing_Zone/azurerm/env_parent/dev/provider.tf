# यह Azure प्रदाता की आवश्यक सुविधाएँ चालू करता है।
provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}
