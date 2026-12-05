# विवरण: यह इन्फ्रास्ट्रक्चर साधन और क्लाउड सेवा की संगतता निर्धारित करता है।
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0, < 5.0"
    }
  }
}
