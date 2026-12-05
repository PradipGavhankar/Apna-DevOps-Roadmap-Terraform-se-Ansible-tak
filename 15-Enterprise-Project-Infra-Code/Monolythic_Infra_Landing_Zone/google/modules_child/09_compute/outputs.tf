# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "instance_group" { value = google_compute_region_instance_group_manager.backend.instance_group }
# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "health_check_id" { value = google_compute_health_check.backend.id }
