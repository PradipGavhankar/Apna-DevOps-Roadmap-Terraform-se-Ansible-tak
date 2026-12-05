# विवरण: यह reusable नाम और टैग को सरलता से बनाता है।
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  }
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "resource_group" {
  source      = "./modules_child/01_resource_group"
  name        = "${local.name_prefix}-rg"
  location    = var.location
  common_tags = local.common_tags
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "virtual_network" {
  source              = "./modules_child/02_virtual_network"
  name                = "${local.name_prefix}-vnet"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  address_space       = [var.vnet_cidr]
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "subnet" {
  source               = "./modules_child/03_subnet"
  name                 = "${local.name_prefix}-aks-snet"
  resource_group_name  = module.resource_group.resource_group_name
  virtual_network_name = module.virtual_network.virtual_network_name
  address_prefixes     = [var.node_subnet_cidr]
  depends_on           = [module.virtual_network]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "managed_identity" {
  source              = "./modules_child/04_managed_identity"
  name                = "${local.name_prefix}-aks-identity"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "container_registry" {
  source              = "./modules_child/05_container_registry"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "key_vault" {
  source              = "./modules_child/06_key_vault"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "log_analytics" {
  source              = "./modules_child/07_log_analytics"
  name                = "${local.name_prefix}-law"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "aks" {
  source                     = "./modules_child/08_aks"
  name                       = "${local.name_prefix}-aks"
  location                   = var.location
  resource_group_name        = module.resource_group.resource_group_name
  dns_prefix                 = "${local.name_prefix}-dns"
  kubernetes_version         = var.kubernetes_version
  node_subnet_id             = module.subnet.subnet_id
  identity_id                = module.managed_identity.identity_id
  log_analytics_workspace_id = module.log_analytics.workspace_id
  node_vm_size               = var.node_vm_size
  node_count                 = var.node_count
  acr_id                     = module.container_registry.registry_id
  common_tags                = local.common_tags
  depends_on                 = [module.subnet, module.managed_identity, module.container_registry, module.log_analytics]
}
