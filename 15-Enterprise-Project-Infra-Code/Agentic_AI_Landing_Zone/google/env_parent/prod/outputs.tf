output "network_id" { value = module.landing_zone.network_id }
output "private_subnet_id" { value = module.landing_zone.private_subnet_id }
output "runtime_service_account" { value = module.landing_zone.runtime_service_account }
output "kms_key_id" { value = module.landing_zone.kms_key_id }
output "artifact_registry_name" { value = module.landing_zone.artifact_registry_name }
output "audit_log_bucket" { value = module.landing_zone.audit_log_bucket }
