# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "resource_group_name" {
  value = module.resource_group.resource_group_name
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "vnet_id" {
  value = module.virtual_network.virtual_network_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "subnet_ids" {
  value = module.subnet.subnet_ids
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "key_vault_uri" {
  value = module.key_vault.vault_uri
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "log_analytics_workspace_id" {
  value = module.log_analytics.workspace_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "storage_account_name" {
  value = module.storage_account.storage_account_name
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "linux_vm_private_ip" {
  value       = module.network_interface_card.private_ip_address
  description = "Private-only address for the Linux application backend."
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "application_gateway_public_ip" {
  value       = module.public_ip.app_gateway_public_ip_address
  description = "Public IP address for the WAF_v2 Application Gateway."
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "application_gateway_fqdn" {
  value       = module.public_ip.app_gateway_public_ip_fqdn
  description = "DNS name for the WAF_v2 Application Gateway."
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "application_nat_public_ip" {
  value       = module.public_ip.nat_public_ip_address
  description = "Static egress IP used by the private application subnet."
}
