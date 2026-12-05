# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source        = "../.."
  project_id    = var.project_id
  region        = var.region
  project_name  = var.project_name
  environment   = "qa"
  subnet_cidr   = "10.73.0.0/20"
  pods_cidr     = "10.74.0.0/16"
  services_cidr = "10.75.0.0/20"
  machine_type  = "e2-standard-4"
  node_count    = 3
}
