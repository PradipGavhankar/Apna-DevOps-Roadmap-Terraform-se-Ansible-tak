# यह मुख्य मॉड्यूल सभी Azure आधारभूत मॉड्यूल जोड़ता है।
locals {
  prefix        = "${var.project_name}-${var.environment}"
  tags          = { project = var.project_name, environment = var.environment, owner = var.owner, managed_by = "terraform" }
  safe          = replace(lower(var.project_name), "-", "")
  storage_name  = substr("${local.safe}${var.environment}mlstore", 0, 24)
  registry_name = substr("${replace(var.project_name, "-", "")}${var.environment}acr", 0, 50)
}
data "azurerm_client_config" "current" {}
module "resource_group" {
  source   = "./modules_child/01_resource_group"
  name     = "${local.prefix}-rg"
  location = var.location
  tags     = local.tags
}
module "network" {
  source              = "./modules_child/02_network"
  name_prefix         = local.prefix
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  vnet_cidr           = var.vnet_cidr
  subnet_cidr         = var.private_subnet_cidr
  tags                = local.tags
}
module "key_vault" {
  source              = "./modules_child/03_key_vault"
  name                = substr("${local.safe}${var.environment}kv", 0, 24)
  name_prefix         = local.prefix
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  tags                = local.tags
}
module "identity" {
  source              = "./modules_child/04_identity"
  name_prefix         = local.prefix
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  key_vault_id        = module.key_vault.vault_id
  tags                = local.tags
}
module "data_store" {
  source              = "./modules_child/05_data_store"
  account_name        = local.storage_name
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  replication_type    = var.replication_type
  tags                = local.tags
}
module "registry" {
  source              = "./modules_child/06_registry"
  name                = local.registry_name
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  tags                = local.tags
}
module "monitoring" {
  source              = "./modules_child/07_monitoring"
  name_prefix         = local.prefix
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  retention_days      = var.retention_days
  tags                = local.tags
}
module "private_endpoint_storage" {
  source              = "./modules_child/08_private_endpoint"
  name                = "${local.prefix}-storage-pe"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  subnet_id           = module.network.subnet_id
  target_resource_id  = module.data_store.storage_account_id
  subresource_name    = "blob"
  private_dns_zones   = ["privatelink.blob.core.windows.net"]
  vnet_id             = module.network.vnet_id
  tags                = local.tags
}
module "private_endpoint_vault" {
  source              = "./modules_child/08_private_endpoint"
  name                = "${local.prefix}-vault-pe"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  subnet_id           = module.network.subnet_id
  target_resource_id  = module.key_vault.vault_id
  subresource_name    = "vault"
  private_dns_zones   = ["privatelink.vaultcore.azure.net"]
  vnet_id             = module.network.vnet_id
  tags                = local.tags
}
module "private_endpoint_registry" {
  source              = "./modules_child/08_private_endpoint"
  name                = "${local.prefix}-acr-pe"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  subnet_id           = module.network.subnet_id
  target_resource_id  = module.registry.registry_id
  subresource_name    = "registry"
  private_dns_zones   = ["privatelink.azurecr.io"]
  vnet_id             = module.network.vnet_id
  tags                = local.tags
}
module "workspace" {
  source                  = "./modules_child/09_ml_workspace"
  name                    = "${local.prefix}-mlw"
  location                = module.resource_group.location
  resource_group_name     = module.resource_group.name
  application_insights_id = module.monitoring.application_insights_id
  key_vault_id            = module.key_vault.vault_id
  storage_account_id      = module.data_store.storage_account_id
  container_registry_id   = module.registry.registry_id
  identity_id             = module.identity.identity_id
  key_id                  = module.key_vault.key_id
  depends_on              = [module.identity]
  tags                    = local.tags
}
module "workspace_access" {
  source                 = "./modules_child/10_workspace_access"
  storage_account_id     = module.data_store.storage_account_id
  registry_id            = module.registry.registry_id
  key_vault_id           = module.key_vault.vault_id
  workspace_principal_id = module.workspace.workspace_principal_id
}
module "private_endpoint_workspace" {
  source              = "./modules_child/08_private_endpoint"
  name                = "${local.prefix}-mlw-pe"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  subnet_id           = module.network.subnet_id
  target_resource_id  = module.workspace.workspace_id
  subresource_name    = "amlworkspace"
  private_dns_zones   = ["privatelink.api.azureml.ms", "privatelink.notebooks.azure.net", "privatelink.instances.azureml.ms"]
  vnet_id             = module.network.vnet_id
  tags                = local.tags
}
