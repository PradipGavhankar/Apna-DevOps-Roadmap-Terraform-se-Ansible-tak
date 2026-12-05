output "resource_group_name" { value = module.network.resource_group_name }
output "vnet_id" { value = module.network.vnet_id }
output "runtime_subnet_id" { value = module.network.runtime_subnet_id }
output "managed_identity_id" { value = module.identity.identity_id }
output "ai_account_id" { value = module.ai_service.ai_account_id }
output "ai_endpoint" { value = module.ai_service.ai_endpoint }
output "key_vault_uri" { value = module.key_vault.key_vault_uri }
output "log_analytics_workspace_id" { value = module.logging.workspace_id }
