# यह Cloud Logging में अलग जाँच-अभिलेख भंडार और अवधि बनाता है।
resource "google_logging_project_bucket_config" "audit" {
  project        = var.project_id
  location       = var.region
  bucket_id      = "data-infra-audit"
  retention_days = 90
  description    = "डेटा आधार के audit logs का सीमित भंडारण।"
}
