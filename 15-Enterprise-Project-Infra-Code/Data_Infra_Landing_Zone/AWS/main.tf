# ये मान AWS संसाधनों के नाम और चिह्न बनाते हैं।
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    project     = var.project_name
    environment = var.environment
    owner       = "data-platform"
    managed_by  = "terraform"
  }
}

# यह निजी जाल और S3 तक सुरक्षित रास्ता बनाता है।
module "network" {
  source               = "./modules_child/01_network"
  name_prefix          = local.name_prefix
  aws_region           = var.aws_region
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  private_subnet_cidrs = var.private_subnet_cidrs
  common_tags          = local.common_tags
}

module "kms" {
  source      = "./modules_child/02_kms"
  name_prefix = local.name_prefix
  common_tags = local.common_tags
}

module "storage" {
  source      = "./modules_child/03_storage"
  bucket_name = var.bucket_name
  kms_key_arn = module.kms.key_arn
  common_tags = local.common_tags
}

module "identity" {
  source       = "./modules_child/04_identity"
  name_prefix  = local.name_prefix
  aws_region   = var.aws_region
  catalog_name = var.catalog_name
  bucket_arn   = module.storage.bucket_arn
  kms_key_arn  = module.kms.key_arn
  common_tags  = local.common_tags
}

module "catalog_analytics" {
  source        = "./modules_child/05_catalog_analytics"
  name_prefix   = local.name_prefix
  catalog_name  = var.catalog_name
  bucket_name   = module.storage.bucket_name
  glue_role_arn = module.identity.glue_role_arn
  kms_key_arn   = module.kms.key_arn
  common_tags   = local.common_tags
}

module "logging" {
  source      = "./modules_child/06_logging"
  name_prefix = local.name_prefix
  kms_key_arn = module.kms.key_arn
  common_tags = local.common_tags
}
