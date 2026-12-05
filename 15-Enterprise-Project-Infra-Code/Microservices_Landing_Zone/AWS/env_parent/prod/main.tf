# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source               = "../.."
  aws_region           = var.aws_region
  project_name         = var.project_name
  environment          = "prod"
  vpc_cidr             = "10.52.0.0/16"
  public_subnet_cidrs  = ["10.52.0.0/24", "10.52.1.0/24"]
  private_subnet_cidrs = ["10.52.10.0/24", "10.52.11.0/24"]
  cluster_version      = var.cluster_version
  node_instance_type   = "m6i.large"
  node_desired_size    = 3
}
