# विवरण: यह reusable नाम और टैग को सरलता से बनाता है।
locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "gcp_vpc" {
  source        = "./modules_child/01_vpc"
  project_id    = var.project_id
  region        = var.region
  name_prefix   = local.name_prefix
  subnet_cidr   = var.subnet_cidr
  pods_cidr     = var.pods_cidr
  services_cidr = var.services_cidr
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "firewall_nat" {
  source       = "./modules_child/02_firewall_nat"
  project_id   = var.project_id
  region       = var.region
  name_prefix  = local.name_prefix
  network_name = module.gcp_vpc.network_name
  depends_on   = [module.gcp_vpc]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "runtime_identity" {
  source      = "./modules_child/03_runtime_identity"
  project_id  = var.project_id
  name_prefix = local.name_prefix
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "gcp_kms" {
  source      = "./modules_child/04_kms"
  project_id  = var.project_id
  region      = var.region
  name_prefix = local.name_prefix
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "artifact_registry" {
  source      = "./modules_child/05_artifact_registry"
  project_id  = var.project_id
  region      = var.region
  name_prefix = local.name_prefix
  kms_key_id  = module.gcp_kms.kms_key_id
  depends_on  = [module.gcp_kms]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "gke" {
  source               = "./modules_child/06_gke"
  project_id           = var.project_id
  region               = var.region
  name_prefix          = local.name_prefix
  network_name         = module.gcp_vpc.network_name
  subnet_name          = module.gcp_vpc.subnet_name
  pods_range_name      = module.gcp_vpc.pods_range_name
  services_range_name  = module.gcp_vpc.services_range_name
  node_service_account = module.runtime_identity.service_account_email
  kms_key_id           = module.gcp_kms.kms_key_id
  machine_type         = var.machine_type
  node_count           = var.node_count
  depends_on           = [module.gcp_vpc, module.firewall_nat, module.runtime_identity, module.gcp_kms]
}
