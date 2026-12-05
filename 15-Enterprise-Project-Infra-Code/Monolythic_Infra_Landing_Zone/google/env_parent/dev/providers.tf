# विवरण: यह सेटअप इंफ्रास्ट्रक्चर साधन के संस्करण, क्लाउड क्लाउड सेवा और राज्य भंडारण की संगतता तय करता है।
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 6.0, < 8.0"
    }
  }
}

# विवरण: यह क्लाउड सेवा का क्षेत्र और पहुँच आधार तय करता है।
provider "google" {
  project = var.project_id
  region  = var.region
}

# विवरण: यह क्लाउड सेवा का क्षेत्र और पहुँच आधार तय करता है।
provider "google-beta" {
  project = var.project_id
  region  = var.region
}
