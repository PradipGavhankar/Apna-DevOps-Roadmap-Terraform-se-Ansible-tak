# यह मुख्य मॉड्यूल Google Cloud के मशीन अधिगम आधार जोड़ता है।
locals {
  prefix      = "${var.project_name}-${var.environment}"
  labels      = { project = var.project_name, environment = var.environment, owner = replace(lower(var.owner), "_", "-"), managed_by = "terraform" }
  bucket_name = "${var.project_id}-${var.environment}-ml-data"
  repo_id     = "${local.prefix}-ml-artifacts"
}
module "project_services" {
  source     = "./modules_child/01_project_services"
  project_id = var.project_id
  services   = ["compute.googleapis.com", "notebooks.googleapis.com", "aiplatform.googleapis.com", "storage.googleapis.com", "artifactregistry.googleapis.com", "cloudkms.googleapis.com", "logging.googleapis.com", "monitoring.googleapis.com"]
}
module "network" {
  source      = "./modules_child/02_network"
  name_prefix = local.prefix
  project_id  = var.project_id
  region      = var.region
  subnet_cidr = var.subnet_cidr
  depends_on  = [module.project_services]
}
module "identity" {
  source      = "./modules_child/06_identity"
  name_prefix = local.prefix
  project_id  = var.project_id
  depends_on  = [module.project_services]
}
module "kms" {
  source      = "./modules_child/03_kms"
  name_prefix = local.prefix
  project_id  = var.project_id
  region      = var.region
  labels      = local.labels
  depends_on  = [module.project_services]
}
module "data_store" {
  source                          = "./modules_child/04_data_store"
  bucket_name                     = local.bucket_name
  project_id                      = var.project_id
  region                          = var.region
  storage_class                   = var.storage_class
  kms_key_id                      = module.kms.key_id
  workbench_service_account_email = module.identity.service_account_email
  labels                          = local.labels
}
module "registry" {
  source                          = "./modules_child/05_registry"
  project_id                      = var.project_id
  region                          = var.region
  repository_id                   = local.repo_id
  workbench_service_account_email = module.identity.service_account_email
  labels                          = local.labels
  depends_on                      = [module.project_services]
}
module "logging" {
  source         = "./modules_child/07_logging"
  project_id     = var.project_id
  name_prefix    = local.prefix
  retention_days = var.retention_days
  depends_on     = [module.project_services]
}
module "workbench" {
  source                = "./modules_child/08_workbench"
  project_id            = var.project_id
  name                  = local.prefix
  zone                  = var.zone
  machine_type          = var.machine_type
  network_id            = module.network.network_id
  subnet_id             = module.network.subnet_id
  service_account_email = module.identity.service_account_email
  labels                = local.labels
  depends_on            = [module.data_store, module.registry, module.project_services]
}
