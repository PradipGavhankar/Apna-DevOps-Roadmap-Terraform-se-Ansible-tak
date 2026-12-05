# यह निजी Cloud Storage झील में समान पहुँच नियम और संस्करण रखना चालू करता है।
resource "google_storage_bucket" "lake" {
  name                        = var.bucket_name
  project                     = var.project_id
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  labels                      = var.labels
  versioning { enabled = true }
  encryption { default_kms_key_name = var.crypto_key_id }
}
