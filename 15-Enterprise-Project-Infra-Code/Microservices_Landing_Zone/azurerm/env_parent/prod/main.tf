# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source             = "../.."
  project_name       = var.project_name
  environment        = "prod"
  location           = var.location
  vnet_cidr          = "10.62.0.0/16"
  node_subnet_cidr   = "10.62.10.0/24"
  node_vm_size       = "Standard_D8s_v5"
  node_count         = 3
  kubernetes_version = var.kubernetes_version
}
