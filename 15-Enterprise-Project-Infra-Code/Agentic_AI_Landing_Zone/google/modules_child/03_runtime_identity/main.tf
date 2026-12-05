# यह सेवा पहचान केवल मॉडल से उत्तर पाने का अधिकार पाती है।
resource "google_service_account" "runtime" {
  project      = var.project_id
  account_id   = "${var.name}-runtime"
  display_name = "${var.name} agent runtime identity"
}
resource "google_project_iam_member" "vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.runtime.email}"
}
output "service_account_email" { value = google_service_account.runtime.email }
