# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "certificate_id" {
  value = google_compute_managed_ssl_certificate.app.id
}
