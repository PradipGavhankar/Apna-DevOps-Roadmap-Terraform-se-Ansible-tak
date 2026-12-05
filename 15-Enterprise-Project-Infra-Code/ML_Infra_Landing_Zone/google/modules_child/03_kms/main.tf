# यह बदलती Cloud KMS सुरक्षा कुंजी बनाता है।
resource "google_kms_key_ring" "this" {
  name     = "${var.name_prefix}-keyring"
  project  = var.project_id
  location = var.region
}
resource "google_kms_crypto_key" "this" {
  name            = "${var.name_prefix}-data-key"
  key_ring        = google_kms_key_ring.this.id
  rotation_period = "7776000s"
  purpose         = "ENCRYPT_DECRYPT"
  labels          = var.labels
  lifecycle { prevent_destroy = true }
}
data "google_storage_project_service_account" "this" {
  project = var.project_id
}
resource "google_kms_crypto_key_iam_member" "storage" {
  crypto_key_id = google_kms_crypto_key.this.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_storage_project_service_account.this.email_address}"
}
