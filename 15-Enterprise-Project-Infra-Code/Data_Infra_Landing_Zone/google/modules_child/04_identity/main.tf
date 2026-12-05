# यह स्थायी key के बिना डेटा-पाठक सेवा पहचान बनाता है।
resource "google_service_account" "reader" {
  project      = var.project_id
  account_id   = "data-${var.environment}-reader"
  display_name = "${var.project_name} data reader"
  description  = "डेटा पढ़ने के लिए managed workload identity।"
}

resource "google_storage_bucket_iam_member" "reader" {
  bucket = var.bucket_name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.reader.email}"
}
