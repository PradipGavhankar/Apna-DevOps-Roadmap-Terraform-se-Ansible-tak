# विवरण: यह सेटअप इंफ्रास्ट्रक्चर साधन के संस्करण, क्लाउड क्लाउड सेवा और राज्य भंडारण की संगतता तय करता है।
terraform {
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
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_project_service_identity" "storage" {
  # विवरण: यह क्लाउड सेवा का क्षेत्र और पहुँच आधार तय करता है।
  provider = google-beta
  project  = var.project_id
  service  = "storage.googleapis.com"
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_project_service_identity" "secret_manager" {
  # विवरण: यह क्लाउड सेवा का क्षेत्र और पहुँच आधार तय करता है।
  provider = google-beta
  project  = var.project_id
  service  = "secretmanager.googleapis.com"
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_kms_key_ring" "this" {
  name     = "${var.name_prefix}-keyring"
  project  = var.project_id
  location = var.region
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_kms_crypto_key" "data" {
  name            = "${var.name_prefix}-data-key"
  key_ring        = google_kms_key_ring.this.id
  rotation_period = "7776000s"
  purpose         = "ENCRYPT_DECRYPT"
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_kms_crypto_key_iam_member" "storage" {
  crypto_key_id = google_kms_crypto_key.data.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.storage.email}"
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_kms_crypto_key_iam_member" "secret_manager" {
  crypto_key_id = google_kms_crypto_key.data.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.secret_manager.email}"
}
