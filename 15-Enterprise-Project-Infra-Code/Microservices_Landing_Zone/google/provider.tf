# विवरण: यह इन्फ्रास्ट्रक्चर साधन और क्लाउड सेवा की संगतता निर्धारित करता है।
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
  }
}
