# यह संचालन अभिलेखों के लिए सीमित अवधि वाला भंडार बनाता है।
resource "google_logging_project_bucket_config" "this" {
  project        = var.project_id
  location       = "global"
  bucket_id      = "${var.name_prefix}-logs"
  description    = "ML प्लेटफॉर्म के संचालन logs"
  retention_days = var.retention_days
}
resource "google_logging_project_sink" "this" {
  name                   = "${var.name_prefix}-sink"
  project                = var.project_id
  destination            = "logging.googleapis.com/${google_logging_project_bucket_config.this.id}"
  filter                 = "resource.type=\"aiplatform.googleapis.com/WorkbenchInstance\" OR resource.type=\"gce_instance\""
  unique_writer_identity = true
}
