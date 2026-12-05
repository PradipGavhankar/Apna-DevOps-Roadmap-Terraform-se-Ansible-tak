# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "google_artifact_registry_repository" "services" {
  location      = var.region
  repository_id = "${var.name_prefix}-services"
  project       = var.project_id
  format        = "DOCKER"
  description   = "Microservice container images"

  docker_config {
    immutable_tags = true
  }

  kms_key_name = var.kms_key_id

  cleanup_policy_dry_run = false
  cleanup_policies {
    id     = "keep-recent-versions"
    action = "KEEP"
    most_recent_versions {
      keep_count = 20
    }
  }
}
