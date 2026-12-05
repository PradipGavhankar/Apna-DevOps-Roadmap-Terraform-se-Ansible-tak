# यह पर्यावरण की Terraform जड़ में प्रदाता की संगत सीमा तय करता है।
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = ">= 4.0, < 5.0" }
  }
}
