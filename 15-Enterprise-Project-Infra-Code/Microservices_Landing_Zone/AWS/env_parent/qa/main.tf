# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source               = "../.."
  aws_region           = var.aws_region
  project_name         = var.project_name
  environment          = "qa"
  vpc_cidr             = "10.51.0.0/16"
  public_subnet_cidrs  = ["10.51.0.0/24", "10.51.1.0/24"]
  private_subnet_cidrs = ["10.51.10.0/24", "10.51.11.0/24"]
  cluster_version      = var.cluster_version
  node_instance_type   = "t3.large"
  node_desired_size    = 3
}
