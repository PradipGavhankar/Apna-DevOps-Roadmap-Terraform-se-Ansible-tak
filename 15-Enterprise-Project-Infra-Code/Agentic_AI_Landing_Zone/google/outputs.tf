output "network_id" { value = module.network.network_id }
output "private_subnet_id" { value = module.network.subnet_id }
output "runtime_service_account" { value = module.identity.service_account_email }
output "kms_key_id" { value = module.kms.crypto_key_id }
output "artifact_registry_name" { value = module.registry.repository_name }
output "audit_log_bucket" { value = module.logging.audit_bucket_id }
