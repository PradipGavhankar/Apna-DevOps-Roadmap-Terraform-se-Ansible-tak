# यह मूल ढाँचा सेवा-सूचियों, निजी जाल और कृत्रिम बुद्धि का आधार जोड़ता है।
module "apis" {
  source     = "./modules_child/01_apis"
  project_id = var.project_id
}
module "network" {
  source      = "./modules_child/02_network"
  name        = var.name
  project_id  = var.project_id
  region      = var.region
  subnet_cidr = var.subnet_cidr
  depends_on  = [module.apis]
}
module "identity" {
  source     = "./modules_child/03_runtime_identity"
  name       = var.name
  project_id = var.project_id
  depends_on = [module.apis]
}
module "kms" {
  source     = "./modules_child/04_kms"
  name       = var.name
  project_id = var.project_id
  region     = var.region
  depends_on = [module.apis]
}
module "registry" {
  source     = "./modules_child/05_artifact_registry"
  name       = var.name
  project_id = var.project_id
  region     = var.region
  labels     = var.labels
  depends_on = [module.apis]
}
module "logging" {
  source         = "./modules_child/06_logging"
  name           = var.name
  project_id     = var.project_id
  retention_days = var.log_retention_days
  depends_on     = [module.apis]
}
