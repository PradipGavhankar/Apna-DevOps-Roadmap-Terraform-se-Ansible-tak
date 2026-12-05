# यह Azure संसाधनों के नाम और साझा चिह्न तय करता है।
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  tags = {
    project     = var.project_name
    environment = var.environment
    owner       = "data-platform"
    managed_by  = "terraform"
  }
}

data "azurerm_client_config" "current" {}

module "resource_group" {
  source      = "./modules_child/02_resource_group"
  name_prefix = local.name_prefix
  location    = var.location
  tags        = local.tags
}

module "network" {
  source              = "./modules_child/01_network"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.name
  vnet_cidr           = var.vnet_cidr
  subnet_cidr         = var.subnet_cidr
  tags                = local.tags
}

module "key_vault" {
  source                     = "./modules_child/03_key_vault"
  name_prefix                = local.name_prefix
  key_vault_name             = var.key_vault_name
  location                   = var.location
  resource_group_name        = module.resource_group.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  vnet_id                    = module.network.vnet_id
  private_endpoint_subnet_id = module.network.private_endpoint_subnet_id
  tags                       = local.tags
}

module "data_lake" {
  source                     = "./modules_child/04_data_lake"
  name_prefix                = local.name_prefix
  storage_account_name       = var.storage_account_name
  resource_group_name        = module.resource_group.name
  location                   = var.location
  replication_type           = var.replication_type
  vnet_id                    = module.network.vnet_id
  private_endpoint_subnet_id = module.network.private_endpoint_subnet_id
  tags                       = local.tags
}

module "identity" {
  source              = "./modules_child/05_identity"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.name
  storage_account_id  = module.data_lake.storage_account_id
  tags                = local.tags
}

module "governance" {
  source                      = "./modules_child/06_governance"
  purview_name                = var.purview_name
  managed_resource_group_name = var.managed_resource_group_name
  resource_group_name         = module.resource_group.name
  location                    = var.location
  tags                        = local.tags
}

module "monitoring" {
  source              = "./modules_child/07_monitoring"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.name
  tags                = local.tags
}
