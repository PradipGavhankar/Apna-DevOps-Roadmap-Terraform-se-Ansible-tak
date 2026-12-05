# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "service_account_email" {
  value = google_service_account.gke_nodes.email
}
