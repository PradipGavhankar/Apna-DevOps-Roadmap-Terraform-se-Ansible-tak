# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "operations_bucket_id" { value = google_logging_project_bucket_config.operations.id }
