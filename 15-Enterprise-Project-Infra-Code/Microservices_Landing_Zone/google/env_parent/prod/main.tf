# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source        = "../.."
  project_id    = var.project_id
  region        = var.region
  project_name  = var.project_name
  environment   = "prod"
  subnet_cidr   = "10.76.0.0/20"
  pods_cidr     = "10.77.0.0/16"
  services_cidr = "10.78.0.0/20"
  machine_type  = "e2-standard-8"
  node_count    = 3
}
