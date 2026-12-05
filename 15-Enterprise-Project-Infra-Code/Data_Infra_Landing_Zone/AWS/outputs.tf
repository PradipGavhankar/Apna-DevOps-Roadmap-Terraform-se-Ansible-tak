output "vpc_id" { value = module.network.vpc_id }
output "private_subnet_ids" { value = module.network.private_subnet_ids }
output "data_bucket_name" { value = module.storage.bucket_name }
output "glue_catalog_name" { value = module.catalog_analytics.catalog_name }
output "glue_crawler_name" { value = module.catalog_analytics.crawler_name }
output "athena_workgroup_name" { value = module.catalog_analytics.workgroup_name }
output "kms_key_arn" { value = module.kms.key_arn }
output "log_group_name" { value = module.logging.log_group_name }
