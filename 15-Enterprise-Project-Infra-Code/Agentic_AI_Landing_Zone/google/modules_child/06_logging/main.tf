# यह अभिलेख-भंडार जाँच के प्रमाण सामान्य अवधि से अधिक रखता है।
resource "google_logging_project_bucket_config" "audit" {
  project        = var.project_id
  location       = "global"
  bucket_id      = "${var.name}-audit"
  description    = "Agentic AI platform audit logs"
  retention_days = var.retention_days
}
resource "google_logging_project_sink" "audit" {
  name                   = "${var.name}-audit-sink"
  project                = var.project_id
  destination            = "logging.googleapis.com/projects/${var.project_id}/locations/global/buckets/${google_logging_project_bucket_config.audit.bucket_id}"
  filter                 = "log_id(\"cloudaudit.googleapis.com/activity\") OR log_id(\"cloudaudit.googleapis.com/data_access\")"
  unique_writer_identity = true
}
resource "google_project_iam_member" "sink_writer" {
  project = var.project_id
  role    = "roles/logging.bucketWriter"
  member  = google_logging_project_sink.audit.writer_identity
}
output "audit_bucket_id" { value = google_logging_project_bucket_config.audit.id }
