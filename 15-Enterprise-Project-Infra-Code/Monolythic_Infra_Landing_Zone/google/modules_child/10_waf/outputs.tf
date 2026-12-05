# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "waf_policy_id" { value = google_compute_security_policy.waf.id }
