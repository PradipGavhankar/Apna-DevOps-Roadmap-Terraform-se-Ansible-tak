# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "landing_zone" {
  source               = "../.."
  aws_region           = var.aws_region
  project_name         = var.project_name
  environment          = "dev"
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  cluster_version      = var.cluster_version
  node_instance_type   = var.node_instance_type
  node_desired_size    = var.node_desired_size
}
