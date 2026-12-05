# यह निजी पहुँच और सुरक्षा कुंजी वाला आंकड़ा भंडार बनाता है।
resource "google_storage_bucket" "this" {
  name                        = var.bucket_name
  project                     = var.project_id
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  storage_class               = var.storage_class
  versioning { enabled = true }
  encryption { default_kms_key_name = var.kms_key_id }
  labels = var.labels
}
resource "google_storage_bucket_iam_member" "workbench_access" {
  bucket = google_storage_bucket.this.name
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${var.workbench_service_account_email}"
}
