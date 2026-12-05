# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "runtime_service_account_email" { value = google_service_account.runtime.email }
