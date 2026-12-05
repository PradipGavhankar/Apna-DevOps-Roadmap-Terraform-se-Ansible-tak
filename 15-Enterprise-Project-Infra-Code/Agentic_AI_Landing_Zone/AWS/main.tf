# यह मूल ढाँचा सभी आधार मॉड्यूल को जोड़ता है।
module "network" {
  source             = "./modules_child/01_network"
  name               = var.name
  region             = var.region
  vpc_cidr           = var.vpc_cidr
  subnet_cidrs       = var.subnet_cidrs
  availability_zones = var.availability_zones
  tags               = var.tags
}
module "encryption_logs" {
  source             = "./modules_child/03_kms_logs"
  name               = var.name
  region             = var.region
  log_retention_days = var.log_retention_days
  tags               = var.tags
}
module "identity" {
  source                   = "./modules_child/02_identity"
  name                     = var.name
  trusted_runtime_role_arn = var.trusted_runtime_role_arn
  model_arn                = var.model_arn
  tags                     = var.tags
}
module "registry" {
  source      = "./modules_child/04_registry"
  name        = var.name
  kms_key_arn = module.encryption_logs.kms_key_arn
  keep_images = var.keep_images
  tags        = var.tags
}
