# यह Google Cloud संसाधनों के नाम और छोटे चिह्न तय करता है।
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  labels = {
    project     = replace(lower(var.project_name), "-", "_")
    environment = var.environment
    managed_by  = "terraform"
  }
}

module "network" {
  source      = "./modules_child/01_network"
  name_prefix = local.name_prefix
  project_id  = var.project_id
  region      = var.region
  subnet_cidr = var.subnet_cidr
}

module "kms" {
  source      = "./modules_child/02_kms"
  name_prefix = local.name_prefix
  project_id  = var.project_id
  region      = var.region
  labels      = local.labels
}

module "storage" {
  source        = "./modules_child/03_storage"
  bucket_name   = var.bucket_name
  project_id    = var.project_id
  region        = var.region
  crypto_key_id = module.kms.crypto_key_id
  labels        = local.labels
}

module "identity" {
  source       = "./modules_child/04_identity"
  project_id   = var.project_id
  environment  = var.environment
  project_name = var.project_name
  bucket_name  = module.storage.bucket_name
}

module "analytics_catalog" {
  source                = "./modules_child/05_analytics_catalog"
  project_id            = var.project_id
  region                = var.region
  dataset_id            = var.dataset_id
  crypto_key_id         = module.kms.crypto_key_id
  service_account_email = module.identity.service_account_email
  labels                = local.labels
}

module "logging" {
  source     = "./modules_child/06_logging"
  project_id = var.project_id
  region     = var.region
}
