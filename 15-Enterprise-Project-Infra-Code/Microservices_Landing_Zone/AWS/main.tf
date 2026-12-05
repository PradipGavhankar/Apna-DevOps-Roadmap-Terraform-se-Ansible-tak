# विवरण: यह reusable नाम और टैग को सरलता से बनाता है।
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  }
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "gcp_vpc" {
  source               = "./modules_child/01_vpc"
  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  aws_region           = var.aws_region
  common_tags          = local.common_tags
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "kms" {
  source      = "./modules_child/02_kms"
  name_prefix = local.name_prefix
  common_tags = local.common_tags
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "iam" {
  source      = "./modules_child/03_iam"
  name_prefix = local.name_prefix
  common_tags = local.common_tags
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "ecr" {
  source      = "./modules_child/04_ecr"
  name_prefix = local.name_prefix
  kms_key_arn = module.kms.kms_key_arn
  common_tags = local.common_tags
  depends_on  = [module.kms]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "cloudwatch" {
  source      = "./modules_child/05_cloudwatch"
  name_prefix = local.name_prefix
  kms_key_arn = module.kms.kms_key_arn
  common_tags = local.common_tags
  depends_on  = [module.kms]
}

# विवरण: यह क्रमबद्ध उप-मॉड्यूल माइक्रोसर्विस आधारभूत ढांचा जोड़ता है।
module "eks" {
  source             = "./modules_child/06_eks"
  name_prefix        = local.name_prefix
  cluster_version    = var.cluster_version
  vpc_id             = module.gcp_vpc.vpc_id
  private_subnet_ids = module.gcp_vpc.private_subnet_ids
  cluster_role_arn   = module.iam.cluster_role_arn
  node_role_arn      = module.iam.node_role_arn
  kms_key_arn        = module.kms.kms_key_arn
  node_instance_type = var.node_instance_type
  node_desired_size  = var.node_desired_size
  common_tags        = local.common_tags
  depends_on         = [module.gcp_vpc, module.kms, module.iam]
}
