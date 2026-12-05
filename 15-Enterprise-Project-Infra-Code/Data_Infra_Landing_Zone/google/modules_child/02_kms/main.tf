# यह Cloud KMS कुंजी-समूह और नियमित बदलाव वाली कुंजी बनाता है।
resource "google_kms_key_ring" "data" {
  name     = "${var.name_prefix}-keyring"
  project  = var.project_id
  location = var.region
}

resource "google_kms_crypto_key" "data" {
  name            = "${var.name_prefix}-data-key"
  key_ring        = google_kms_key_ring.data.id
  rotation_period = "7776000s"
  purpose         = "ENCRYPT_DECRYPT"
  labels          = var.labels
  lifecycle { prevent_destroy = true }
}
