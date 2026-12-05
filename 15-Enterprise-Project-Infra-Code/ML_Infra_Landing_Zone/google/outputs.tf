output "workbench_instance_id" { value = module.workbench.instance_id }
output "data_bucket_url" { value = module.data_store.bucket_url }
output "artifact_registry_url" { value = module.registry.repository_url }
output "kms_key_id" { value = module.kms.key_id }
output "logging_bucket_id" { value = module.logging.logging_bucket_id }
