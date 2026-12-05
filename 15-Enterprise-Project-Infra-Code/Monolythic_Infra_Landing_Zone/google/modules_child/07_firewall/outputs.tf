# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "firewall_names" { value = [google_compute_firewall.backend_ingress.name, google_compute_firewall.backend_iap_ssh.name, google_compute_firewall.backend_egress_dns.name, google_compute_firewall.backend_egress_web.name, google_compute_firewall.backend_egress_deny_other.name] }
