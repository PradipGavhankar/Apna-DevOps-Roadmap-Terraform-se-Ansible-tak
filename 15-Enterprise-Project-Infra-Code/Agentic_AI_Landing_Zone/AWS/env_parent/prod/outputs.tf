output "vpc_id" { value = module.landing_zone.vpc_id }
output "private_subnet_ids" { value = module.landing_zone.private_subnet_ids }
output "runtime_role_arn" { value = module.landing_zone.runtime_role_arn }
output "kms_key_arn" { value = module.landing_zone.kms_key_arn }
output "repository_url" { value = module.landing_zone.repository_url }
