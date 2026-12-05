# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "vpc_name" {
  value = module.vpc_subnets.network_name
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "app_subnet_name" {
  value = module.vpc_subnets.subnet_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "data_subnet_name" {
  description = "Data-service network segment, ready for a separately selected private data service."
  value       = module.vpc_subnets.data_subnet_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "management_subnet_name" {
  description = "Management network segment; no public SSH access is configured."
  value       = module.vpc_subnets.management_subnet_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "app_instance_group" {
  value = module.compute.instance_group
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "load_balancer_ipv4" {
  value = module.load_balancer.ipv4_address
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "managed_certificate_resource" {
  value = module.load_balancer.certificate_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "artifact_bucket_name" {
  value = module.artifact_storage.artifact_bucket_name
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "application_secret_id" {
  value = module.secret_manager.secret_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "logging_bucket_id" {
  value = module.logging.operations_bucket_id
}

# विवरण: यह आउटपुट बन चुके संसाधन की पहचान या उपयोगी जानकारी लौटाता है।
output "kms_key_id" {
  value = module.kms.kms_key_id
}
