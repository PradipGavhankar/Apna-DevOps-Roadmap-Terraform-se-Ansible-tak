# यह ग्राहक-नियंत्रित कुंजी हर तीन महीने में बदलने के लिए तय है।
resource "google_kms_key_ring" "this" {
  name     = "${var.name}-keyring"
  project  = var.project_id
  location = var.region
}
resource "google_kms_crypto_key" "this" {
  name            = "${var.name}-data-key"
  key_ring        = google_kms_key_ring.this.id
  rotation_period = "7776000s"
  lifecycle { prevent_destroy = true }
}
output "crypto_key_id" { value = google_kms_crypto_key.this.id }
