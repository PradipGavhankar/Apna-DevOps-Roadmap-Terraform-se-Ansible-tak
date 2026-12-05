# यह केवल अधिकृत उपयोगकर्ताओं के लिए छवि भंडार बनाता है।
resource "google_artifact_registry_repository" "this" {
  project       = var.project_id
  location      = var.region
  repository_id = var.repository_id
  description   = "ML model और build artifacts के लिए निजी Docker registry"
  format        = "DOCKER"
  labels        = var.labels
}
resource "google_artifact_registry_repository_iam_member" "workbench_reader" {
  project    = google_artifact_registry_repository.this.project
  location   = google_artifact_registry_repository.this.location
  repository = google_artifact_registry_repository.this.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${var.workbench_service_account_email}"
}
