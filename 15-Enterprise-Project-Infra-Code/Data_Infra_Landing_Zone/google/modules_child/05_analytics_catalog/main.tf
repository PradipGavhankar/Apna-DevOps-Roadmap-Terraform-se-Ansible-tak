# यह BigQuery dataset को कूटबद्ध सूची और प्रश्न-आधार बनाता है।
resource "google_bigquery_dataset" "data" {
  project                    = var.project_id
  dataset_id                 = var.dataset_id
  location                   = var.region
  delete_contents_on_destroy = false
  default_encryption_configuration { kms_key_name = var.crypto_key_id }
  labels = var.labels
}

resource "google_bigquery_dataset_iam_member" "reader" {
  project    = var.project_id
  dataset_id = google_bigquery_dataset.data.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${var.service_account_email}"
}
