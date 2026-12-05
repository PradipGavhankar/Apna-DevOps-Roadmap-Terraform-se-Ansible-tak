# यह prod AWS प्रवेश-बिंदु से मूल आधार चलाता है।
module "data_landing_zone" {
  source               = "../.."
  aws_region           = var.aws_region
  project_name         = var.project_name
  environment          = "prod"
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  private_subnet_cidrs = var.private_subnet_cidrs
  bucket_name          = var.bucket_name
  catalog_name         = var.catalog_name
}
