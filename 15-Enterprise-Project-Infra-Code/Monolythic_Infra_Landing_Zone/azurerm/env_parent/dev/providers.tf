# विवरण: यह सेटअप इंफ्रास्ट्रक्चर साधन के संस्करण, क्लाउड क्लाउड सेवा और राज्य भंडारण की संगतता तय करता है।
terraform {
  required_version = ">= 1.16.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0.0"
    }
  }
}

# विवरण: यह क्लाउड सेवा का क्षेत्र और पहुँच आधार तय करता है।
provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = false
    }
  }
}
