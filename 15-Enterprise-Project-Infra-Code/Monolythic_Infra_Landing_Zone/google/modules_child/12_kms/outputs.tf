# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "kms_key_id" { value = google_kms_crypto_key.data.id }
# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "storage_service_identity_email" { value = google_project_service_identity.storage.email }
# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "secret_manager_service_identity_email" { value = google_project_service_identity.secret_manager.email }
