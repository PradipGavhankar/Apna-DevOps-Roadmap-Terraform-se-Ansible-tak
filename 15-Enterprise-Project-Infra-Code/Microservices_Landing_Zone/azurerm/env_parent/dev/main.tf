# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source             = "../.."
  project_name       = var.project_name
  environment        = "dev"
  location           = var.location
  vnet_cidr          = var.vnet_cidr
  node_subnet_cidr   = var.node_subnet_cidr
  node_vm_size       = var.node_vm_size
  node_count         = var.node_count
  kubernetes_version = var.kubernetes_version
}
