# यह मुख्य मॉड्यूल सभी AWS आधारभूत मॉड्यूल जोड़ता है।
data "aws_caller_identity" "current" {}
locals {
  prefix      = "${var.project_name}-${var.environment}"
  tags        = { project = var.project_name, environment = var.environment, owner = var.owner, managed_by = "terraform" }
  bucket_name = "${var.project_name}-${var.environment}-${data.aws_caller_identity.current.account_id}-ml-data"
  repo_name   = "${local.prefix}-ml-artifacts"
}
module "network" {
  source             = "./modules_child/01_network"
  name_prefix        = local.prefix
  region             = var.region
  vpc_cidr           = var.vpc_cidr
  subnet_cidrs       = var.subnet_cidrs
  availability_zones = var.availability_zones
  interface_services = var.interface_services
  tags               = local.tags
}
module "kms" {
  source      = "./modules_child/02_kms"
  name_prefix = local.prefix
  account_id  = data.aws_caller_identity.current.account_id
  region      = var.region
  tags        = local.tags
}
module "data_store" {
  source      = "./modules_child/03_data_store"
  bucket_name = local.bucket_name
  key_arn     = module.kms.key_arn
  tags        = local.tags
}
module "registry" {
  source          = "./modules_child/04_registry"
  repository_name = local.repo_name
  key_arn         = module.kms.key_arn
  tags            = local.tags
}
module "identity" {
  source         = "./modules_child/05_identity"
  name_prefix    = local.prefix
  region         = var.region
  account_id     = data.aws_caller_identity.current.account_id
  bucket_arn     = module.data_store.bucket_arn
  repository_arn = module.registry.repository_arn
  key_arn        = module.kms.key_arn
  tags           = local.tags
}
module "logging" {
  source         = "./modules_child/06_logging"
  name_prefix    = local.prefix
  retention_days = var.log_retention_days
  key_arn        = module.kms.key_arn
  tags           = local.tags
}
module "workbench" {
  source             = "./modules_child/07_workbench"
  domain_name        = local.prefix
  user_name          = var.user_name
  execution_role_arn = module.identity.role_arn
  vpc_id             = module.network.vpc_id
  subnet_ids         = module.network.private_subnet_ids
  security_group_id  = module.network.workbench_security_group_id
  tags               = local.tags
}
