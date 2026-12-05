output "vpc_id" { value = module.network.vpc_id }
output "private_subnet_ids" { value = module.network.private_subnet_ids }
output "runtime_role_arn" { value = module.identity.runtime_role_arn }
output "kms_key_arn" { value = module.encryption_logs.kms_key_arn }
output "log_group_name" { value = module.encryption_logs.log_group_name }
output "repository_url" { value = module.registry.repository_url }
