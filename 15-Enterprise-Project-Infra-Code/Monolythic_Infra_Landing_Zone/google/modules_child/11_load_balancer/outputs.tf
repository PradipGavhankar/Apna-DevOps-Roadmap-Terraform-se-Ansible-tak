# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "ipv4_address" { value = google_compute_global_address.app.address }
