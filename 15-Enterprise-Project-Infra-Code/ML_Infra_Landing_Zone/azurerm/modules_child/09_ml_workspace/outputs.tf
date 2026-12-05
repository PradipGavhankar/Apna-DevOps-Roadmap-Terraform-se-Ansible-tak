output "workspace_id" { value = azurerm_machine_learning_workspace.this.id }
output "workspace_name" { value = azurerm_machine_learning_workspace.this.name }
output "workspace_principal_id" { value = azurerm_machine_learning_workspace.this.identity[0].principal_id }
