output "sagemaker_domain_id" { value = module.workbench.domain_id }
output "sagemaker_user_profile_arn" { value = module.workbench.user_profile_arn }
output "data_bucket_name" { value = module.data_store.bucket_name }
output "artifact_repository_url" { value = module.registry.repository_url }
output "kms_key_arn" { value = module.kms.key_arn }
output "log_group_name" { value = module.logging.log_group_name }
