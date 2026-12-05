# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "cluster_name" {
  value = google_container_cluster.this.name
}
