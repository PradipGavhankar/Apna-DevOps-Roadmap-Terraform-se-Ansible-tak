# यह भंडार कार्यक्रम की छवियों को निजी रूप से अलग रखता है।
resource "google_artifact_registry_repository" "runtime" {
  project       = var.project_id
  location      = var.region
  repository_id = "${var.name}-runtime"
  description   = "Agentic AI runtime image repository"
  format        = "DOCKER"
  labels        = var.labels
}
output "repository_name" { value = google_artifact_registry_repository.runtime.name }
