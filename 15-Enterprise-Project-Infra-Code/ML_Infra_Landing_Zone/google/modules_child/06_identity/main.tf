# यह कार्यस्थल के लिए अलग सेवा पहचान बनाता है।
resource "google_service_account" "this" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-workbench"
  display_name = "${var.name_prefix} ML workbench"
  description  = "सीमित ML कार्यस्थल पहचान"
}
resource "google_project_iam_member" "log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.this.email}"
}
resource "google_project_iam_member" "metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.this.email}"
}
