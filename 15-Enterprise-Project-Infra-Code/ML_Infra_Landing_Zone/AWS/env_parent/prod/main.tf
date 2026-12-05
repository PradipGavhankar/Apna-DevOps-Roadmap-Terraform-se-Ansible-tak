# यह वातावरण AWS के मुख्य मॉड्यूल को मान देता है।
module "platform" {
  source             = "../.."
  project_name       = var.project_name
  environment        = "prod"
  owner              = var.owner
  region             = var.region
  vpc_cidr           = var.vpc_cidr
  subnet_cidrs       = var.subnet_cidrs
  availability_zones = var.availability_zones
  user_name          = var.user_name
  log_retention_days = var.log_retention_days
}
