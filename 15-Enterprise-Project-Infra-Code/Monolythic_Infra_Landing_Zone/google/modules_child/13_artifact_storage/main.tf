# विवरण: यह सेटअप इंफ्रास्ट्रक्चर साधन के संस्करण, क्लाउड क्लाउड सेवा और राज्य भंडारण की संगतता तय करता है।
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
  }
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_storage_bucket" "artifacts" {
  name                        = var.artifact_bucket_name
  project                     = var.project_id
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  versioning {
    enabled = true
  }

  retention_policy {
    retention_period = var.artifact_retention_seconds
  }

  encryption {
    default_kms_key_name = var.kms_key_id
  }


}
