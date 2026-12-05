# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "network_name" {
  value = google_compute_network.this.name
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "subnet_name" {
  value = google_compute_subnetwork.nodes.name
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "pods_range_name" {
  value = "pods"
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "services_range_name" {
  value = "services"
}
