# विवरण: यह स्थानीय मान बार-बार उपयोग होने वाले नाम, टैग और गणना को सरल बनाता है।
locals {
  name_prefix = lower("${var.project_name}-${var.environment}")
  common_tags = {
    project      = var.project_name
    environment  = var.environment
    managed_by   = "terraform"
    owner        = var.owner
    architecture = "monolithic"
  }
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "resource_group" {
  source      = "./modules_child/01_azurerm_resource_group"
  name        = "${local.name_prefix}-rg"
  location    = var.location
  common_tags = local.common_tags
  environment = var.environment
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "virtual_network" {
  source              = "./modules_child/02_azurerm_virtual_network"
  name                = "${local.name_prefix}-vnet"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  address_space       = var.vnet_address_space
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "subnet" {
  source               = "./modules_child/03_azurerm_subnet"
  name_prefix          = local.name_prefix
  resource_group_name  = module.resource_group.resource_group_name
  virtual_network_name = module.virtual_network.virtual_network_name
  subnets              = var.subnets
  depends_on           = [module.virtual_network]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "network_security_groups" {
  source                = "./modules_child/07_azurerm_network_security_groups"
  name_prefix           = local.name_prefix
  location              = var.location
  resource_group_name   = module.resource_group.resource_group_name
  app_gateway_subnet_id = module.subnet.subnet_ids["app_gateway"]
  application_subnet_id = module.subnet.subnet_ids["application"]
  app_gateway_cidr      = var.subnets["app_gateway"].address_prefix
  common_tags           = local.common_tags
  depends_on            = [module.subnet]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "nat_gateway" {
  source                = "./modules_child/08_azurerm_nat_gateway"
  name_prefix           = local.name_prefix
  location              = var.location
  resource_group_name   = module.resource_group.resource_group_name
  application_subnet_id = module.subnet.subnet_ids["application"]
  public_ip_id          = module.public_ip.nat_public_ip_id
  common_tags           = local.common_tags
  depends_on            = [module.subnet, module.public_ip]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "managed_identity" {
  source              = "./modules_child/09_azurerm_managed_identity"
  name                = "${local.name_prefix}-appgw-identity"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "key_vault" {
  source                            = "./modules_child/10_azurerm_key_vault"
  name                              = "${local.name_prefix}-kv"
  location                          = var.location
  resource_group_name               = module.resource_group.resource_group_name
  app_gateway_identity_principal_id = module.managed_identity.principal_id
  common_tags                       = local.common_tags
  depends_on                        = [module.managed_identity]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "log_analytics" {
  source              = "./modules_child/11_azurerm_log_analytics"
  name                = "${local.name_prefix}-law"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "storage_account" {
  source              = "./modules_child/12_azurerm_storage_account"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  replication_type    = var.environment == "prod" ? "GRS" : "LRS"
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "public_ip" {
  source              = "./modules_child/04_azurerm_public_ip"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  common_tags         = local.common_tags
  depends_on          = [module.resource_group]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "network_interface_card" {
  source              = "./modules_child/05_azurerm_network_interface_card"
  name                = "${local.name_prefix}-linux-vm-nic"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  subnet_id           = module.subnet.subnet_ids["application"]
  common_tags         = local.common_tags
  depends_on          = [module.subnet]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "virtual_machine" {
  source                = "./modules_child/06_azurerm_virtual_machine"
  name_prefix           = local.name_prefix
  computer_name         = "${var.project_name}-${var.environment}-vm"
  location              = var.location
  resource_group_name   = module.resource_group.resource_group_name
  network_interface_ids = [module.network_interface_card.network_interface_id]
  admin_username        = var.admin_username
  admin_ssh_public_key  = var.admin_ssh_public_key
  vm_size               = var.linux_vm_size
  common_tags           = local.common_tags
  depends_on            = [module.network_interface_card]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "application_gateway" {
  source                = "./modules_child/13_azurerm_application_gateway"
  name_prefix           = local.name_prefix
  location              = var.location
  resource_group_name   = module.resource_group.resource_group_name
  subnet_id             = module.subnet.subnet_ids["app_gateway"]
  public_ip_id          = module.public_ip.app_gateway_public_ip_id
  identity_id           = module.managed_identity.identity_id
  backend_private_ip    = module.network_interface_card.private_ip_address
  certificate_secret_id = var.app_gateway_certificate_secret_id
  min_capacity          = var.app_gateway_min_capacity
  max_capacity          = var.app_gateway_max_capacity
  common_tags           = local.common_tags
  depends_on            = [module.key_vault, module.virtual_machine]
}
