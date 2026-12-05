output "network_id" { value = module.network.network_id }
output "private_subnetwork_id" { value = module.network.subnetwork_id }
output "data_bucket_name" { value = module.storage.bucket_name }
output "bigquery_dataset_id" { value = module.analytics_catalog.dataset_id }
output "reader_service_account" { value = module.identity.service_account_email }
output "kms_key_id" { value = module.kms.crypto_key_id }
output "audit_log_bucket_id" { value = module.logging.audit_log_bucket_id }
