# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "resource_group_name" {
  value = module.landing_zone.resource_group_name
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "linux_vm_private_ip" {
  value = module.landing_zone.linux_vm_private_ip
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "application_gateway_fqdn" {
  value = module.landing_zone.application_gateway_fqdn
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "application_nat_public_ip" {
  value = module.landing_zone.application_nat_public_ip
}
