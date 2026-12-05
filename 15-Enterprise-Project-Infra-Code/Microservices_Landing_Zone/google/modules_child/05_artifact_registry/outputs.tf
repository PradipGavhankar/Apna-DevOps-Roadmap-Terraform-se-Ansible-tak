# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "repository_id" {
  value = google_artifact_registry_repository.services.id
}
