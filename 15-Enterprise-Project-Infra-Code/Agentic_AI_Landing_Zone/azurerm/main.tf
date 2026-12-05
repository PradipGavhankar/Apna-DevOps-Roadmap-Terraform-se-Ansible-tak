# यह मूल ढाँचा जाल, पहचान, मॉडल, सुरक्षित भंडार और अभिलेख जोड़ता है।
module "network" {
  source                       = "./modules_child/01_network"
  name                         = var.name
  location                     = var.location
  vnet_cidr                    = var.vnet_cidr
  runtime_subnet_cidr          = var.runtime_subnet_cidr
  private_endpoint_subnet_cidr = var.private_endpoint_subnet_cidr
  tags                         = var.tags
}
module "identity" {
  source              = "./modules_child/02_identity"
  name                = var.name
  location            = var.location
  resource_group_name = module.network.resource_group_name
  tags                = var.tags
}
module "logging" {
  source              = "./modules_child/05_logging"
  name                = var.name
  location            = var.location
  resource_group_name = module.network.resource_group_name
  retention_days      = var.log_retention_days
  tags                = var.tags
}
module "ai_service" {
  source                     = "./modules_child/03_ai_service"
  name                       = var.name
  location                   = var.location
  resource_group_name        = module.network.resource_group_name
  runtime_principal_id       = module.identity.principal_id
  vnet_id                    = module.network.vnet_id
  private_endpoint_subnet_id = module.network.private_endpoint_subnet_id
  log_analytics_workspace_id = module.logging.workspace_id
  tags                       = var.tags
}
module "key_vault" {
  source                     = "./modules_child/04_key_vault"
  name                       = "${var.name}-secrets"
  location                   = var.location
  resource_group_name        = module.network.resource_group_name
  tenant_id                  = var.tenant_id
  runtime_principal_id       = module.identity.principal_id
  vnet_id                    = module.network.vnet_id
  private_endpoint_subnet_id = module.network.private_endpoint_subnet_id
  tags                       = var.tags
}
