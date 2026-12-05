# यह वातावरण Google Cloud के मुख्य मॉड्यूल को मान देता है।
module "platform" {
  source         = "../.."
  project_name   = var.project_name
  environment    = "prod"
  owner          = var.owner
  project_id     = var.project_id
  region         = var.region
  zone           = var.zone
  subnet_cidr    = var.subnet_cidr
  machine_type   = var.machine_type
  retention_days = var.retention_days
  storage_class  = var.storage_class
}
