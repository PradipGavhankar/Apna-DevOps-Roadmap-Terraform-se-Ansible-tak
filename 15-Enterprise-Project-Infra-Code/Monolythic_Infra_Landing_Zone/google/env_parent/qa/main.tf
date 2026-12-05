# विवरण: यह स्थानीय मान बार-बार उपयोग होने वाले नाम, टैग और गणना को सरल बनाता है।
locals {
  required_apis = toset([
    "cloudkms.googleapis.com", "compute.googleapis.com", "iam.googleapis.com",
    "iap.googleapis.com", "logging.googleapis.com", "monitoring.googleapis.com",
    "secretmanager.googleapis.com", "serviceusage.googleapis.com", "storage.googleapis.com",
  ])
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_project_service" "required" {
  for_each           = local.required_apis
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "vpc_subnets" {
  source                 = "../../modules_child/05_vpc_subnets"
  project_id             = var.project_id
  region                 = var.region
  name_prefix            = var.resource_prefix
  subnet_cidr            = var.subnet_cidr
  data_subnet_cidr       = var.data_subnet_cidr
  management_subnet_cidr = var.management_subnet_cidr
  depends_on             = [google_project_service.required]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "router_nat" {
  source      = "../../modules_child/06_router_nat"
  project_id  = var.project_id
  region      = var.region
  name_prefix = var.resource_prefix
  network_id  = module.vpc_subnets.network_id
  depends_on  = [module.vpc_subnets]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "firewall" {
  source       = "../../modules_child/07_firewall"
  project_id   = var.project_id
  name_prefix  = var.resource_prefix
  network_id   = module.vpc_subnets.network_id
  backend_tag  = "${var.resource_prefix}-app"
  backend_port = 8080
  depends_on   = [module.vpc_subnets]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "runtime_identity" {
  source      = "../../modules_child/08_runtime_identity"
  project_id  = var.project_id
  name_prefix = var.resource_prefix
  depends_on  = [google_project_service.required]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "compute" {
  source                        = "../../modules_child/09_compute"
  project_id                    = var.project_id
  region                        = var.region
  name_prefix                   = var.resource_prefix
  subnet_id                     = module.vpc_subnets.subnet_id
  runtime_service_account_email = module.runtime_identity.runtime_service_account_email
  backend_tag                   = "${var.resource_prefix}-app"
  machine_type                  = var.machine_type
  boot_image                    = var.boot_image
  min_replicas                  = var.min_replicas
  max_replicas                  = var.max_replicas
  backend_port                  = 8080
  depends_on                    = [module.router_nat, module.firewall, module.runtime_identity]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "waf" {
  source      = "../../modules_child/10_waf"
  project_id  = var.project_id
  name_prefix = var.resource_prefix
  depends_on  = [google_project_service.required]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "load_balancer" {
  source              = "../../modules_child/11_load_balancer"
  project_id          = var.project_id
  name_prefix         = var.resource_prefix
  certificate_domains = var.certificate_domains
  backend_group       = module.compute.instance_group
  health_check_id     = module.compute.health_check_id
  waf_policy_id       = module.waf.waf_policy_id
  depends_on          = [module.compute, module.waf]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "kms" {
  source      = "../../modules_child/12_kms"
  project_id  = var.project_id
  region      = var.region
  name_prefix = var.resource_prefix
  depends_on  = [google_project_service.required]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "artifact_storage" {
  source                     = "../../modules_child/13_artifact_storage"
  project_id                 = var.project_id
  region                     = var.region
  name_prefix                = var.resource_prefix
  artifact_bucket_name       = var.artifact_bucket_name
  artifact_retention_seconds = var.artifact_retention_seconds
  kms_key_id                 = module.kms.kms_key_id
  depends_on                 = [module.kms]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "secret_manager" {
  source      = "../../modules_child/14_secret_manager"
  project_id  = var.project_id
  region      = var.region
  name_prefix = var.resource_prefix
  kms_key_id  = module.kms.kms_key_id
  depends_on  = [module.kms]
}

# विवरण: यह उप-मॉड्यूल क्रमबद्ध पुनःप्रयोग योग्य संसाधनों को अलग से प्रबंधित करता है।
module "logging" {
  source             = "../../modules_child/15_logging"
  project_id         = var.project_id
  region             = var.region
  name_prefix        = var.resource_prefix
  log_retention_days = var.log_retention_days
  depends_on         = [google_project_service.required]
}
