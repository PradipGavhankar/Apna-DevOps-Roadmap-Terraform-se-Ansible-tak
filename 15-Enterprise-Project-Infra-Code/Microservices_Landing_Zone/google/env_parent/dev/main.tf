# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source        = "../.."
  project_id    = var.project_id
  region        = var.region
  project_name  = var.project_name
  environment   = "dev"
  subnet_cidr   = var.subnet_cidr
  pods_cidr     = var.pods_cidr
  services_cidr = var.services_cidr
  machine_type  = var.machine_type
  node_count    = var.node_count
}
