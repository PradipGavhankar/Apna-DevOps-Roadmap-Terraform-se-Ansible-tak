# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "gke_cluster_name" {
  value = module.gke.cluster_name
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "artifact_repository" {
  value = module.artifact_registry.repository_id
}
