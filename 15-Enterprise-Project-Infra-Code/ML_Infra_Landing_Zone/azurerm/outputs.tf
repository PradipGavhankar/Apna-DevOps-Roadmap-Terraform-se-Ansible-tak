output "resource_group_name" { value = module.resource_group.name }
output "machine_learning_workspace_id" { value = module.workspace.workspace_id }
output "storage_account_name" { value = module.data_store.storage_account_name }
output "container_registry_login_server" { value = module.registry.login_server }
output "key_vault_id" { value = module.key_vault.vault_id }
output "log_analytics_workspace_id" { value = module.monitoring.log_analytics_id }
